#!/bin/bash

# Firebase Distribution Script
# Builds and distributes app to Firebase App Distribution
# Usage: ./scripts/distribute_firebase.sh staging|production [bump_type] [--android|--ios] [--restore-staging] [--skip-version] [--skip-notes]

set -e

# Load Firebase app IDs from configuration
if [ -f ".firebase/app_ids.conf" ]; then
  source .firebase/app_ids.conf
fi

ENVIRONMENT=$1
BUMP_TYPE=""
PLATFORM="both"
RESTORE_STAGING=false
SKIP_VERSION=false
SKIP_NOTES=false

# Parse first non-flag argument as bump type if it's not a flag
shift
if [[ $# -gt 0 ]] && [[ ! "$1" =~ ^-- ]]; then
    BUMP_TYPE=$1
    shift
fi

# Parse remaining arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --android)
            PLATFORM="android"
            shift
            ;;
        --ios)
            PLATFORM="ios"
            shift
            ;;
        --restore-staging)
            RESTORE_STAGING=true
            shift
            ;;
        --skip-version)
            SKIP_VERSION=true
            shift
            ;;
        --skip-notes)
            SKIP_NOTES=true
            shift
            ;;
        *)
            echo "❌ Unknown option: $1"
            exit 1
            ;;
    esac
done

if [ -z "$ENVIRONMENT" ]; then
    echo "❌ Error: Environment not specified"
    echo "Usage: ./scripts/distribute_firebase.sh staging|production [bump_type] [--android|--ios] [--restore-staging] [--skip-version] [--skip-notes]"
    echo ""
    echo "bump_type: major|minor|patch|build (optional, will prompt if not provided)"
    exit 1
fi

echo "🚀 Firebase Distribution Script"
echo "================================"
echo "Environment: $ENVIRONMENT"
echo "Platform: $PLATFORM"
echo ""

# Step 0a: Version bump
if [ "$SKIP_VERSION" = false ]; then
    echo "📦 Step 0a/5: Version Management"
    echo "--------------------------------"

    # Get current version
    CURRENT_VERSION=$(grep "^version:" pubspec.yaml | sed 's/version: //')
    echo "Current version: $CURRENT_VERSION"

    # Prompt for bump type if not provided
    if [ -z "$BUMP_TYPE" ]; then
        echo ""
        echo "How do you want to bump the version?"
        echo "  1) major  - ${CURRENT_VERSION} → X.0.0+N (breaking changes)"
        echo "  2) minor  - ${CURRENT_VERSION} → 2.X.0+N (new features)"
        echo "  3) patch  - ${CURRENT_VERSION} → 2.6.X+N (bug fixes)"
        echo "  4) build  - ${CURRENT_VERSION} → 2.6.0+X (no code changes)"
        echo "  5) skip   - Keep current version"
        echo ""
        read -p "Select option [1-5]: " BUMP_CHOICE

        case $BUMP_CHOICE in
            1) BUMP_TYPE="major" ;;
            2) BUMP_TYPE="minor" ;;
            3) BUMP_TYPE="patch" ;;
            4) BUMP_TYPE="build" ;;
            5) BUMP_TYPE="skip" ;;
            *)
                echo "❌ Invalid choice"
                exit 1
                ;;
        esac
    fi

    if [ "$BUMP_TYPE" != "skip" ]; then
        echo ""
        echo "Bumping version ($BUMP_TYPE)..."
        ./scripts/bump_version.sh "$BUMP_TYPE"
        NEW_VERSION=$(grep "^version:" pubspec.yaml | sed 's/version: //')
        echo "✅ Version bumped: $CURRENT_VERSION → $NEW_VERSION"
    else
        echo "⏭️  Skipping version bump"
    fi
else
    echo "⏭️  Step 0a/5: Skipping version bump (--skip-version flag)"
fi

echo ""

# Step 0b: Release notes
if [ "$SKIP_NOTES" = false ]; then
    echo "📝 Step 0b/5: Release Notes"
    echo "---------------------------"

    if [ -f "release_notes.txt" ]; then
        echo "Current release notes:"
        echo "----------------------"
        cat release_notes.txt
        echo "----------------------"
    else
        echo "No release notes file found."
    fi

    echo ""
    read -p "Do you want to update release notes? [y/N]: " UPDATE_NOTES

    if [[ "$UPDATE_NOTES" =~ ^[Yy]$ ]]; then
        ./scripts/update_release_notes.sh "$ENVIRONMENT"
    else
        echo "⏭️  Keeping current release notes"
    fi
else
    echo "⏭️  Step 0b/5: Skipping release notes update (--skip-notes flag)"
fi

echo ""

# Step 1: Set environment
echo "📝 Step 1/4: Setting environment..."
./scripts/set_environment.sh "$ENVIRONMENT"
echo ""

# Step 2: Clean and prepare
echo "🧹 Step 2/4: Cleaning build artifacts..."
flutter clean
flutter pub get
echo "✅ Clean complete"
echo ""

# Step 3: Build platforms
if [ "$PLATFORM" = "both" ] || [ "$PLATFORM" = "android" ]; then
    echo "🤖 Step 3/4: Building Android..."
    flutter build apk --release
    echo "✅ Android APK built: build/app/outputs/apk/release/app-release.apk"
    echo ""
fi

if [ "$PLATFORM" = "both" ] || [ "$PLATFORM" = "ios" ]; then
    echo "🍎 Step 3/4: Building and distributing iOS..."

    # Export Firebase iOS app ID for Fastlane to use
    if [ -z "$FIREBASE_IOS_APP_ID" ]; then
      echo "⚠️  Warning: FIREBASE_IOS_APP_ID not set"
      echo "   iOS distribution may fail if Fastlane needs it"
      echo "   Run: ./scripts/firebase_init.sh"
    fi
    export FIREBASE_IOS_APP_ID

    cd ios
    pod install
    bundle exec fastlane staging  # or production, depending on $ENVIRONMENT
    cd ..
    echo "✅ iOS built and distributed to Firebase"
    echo ""
fi

# Step 4: Distribute to Firebase
echo "☁️ Step 4/4: Distributing to Firebase..."

if [ "$PLATFORM" = "both" ] || [ "$PLATFORM" = "android" ]; then
    echo "📤 Uploading Android APK..."

    # Determine Android app ID
    if [ -z "$FIREBASE_ANDROID_APP_ID" ]; then
      echo "❌ Error: FIREBASE_ANDROID_APP_ID not set"
      echo "   Run: ./scripts/firebase_init.sh"
      echo "   Or set FIREBASE_ANDROID_APP_ID environment variable"
      exit 1
    fi

    firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
        --app "$FIREBASE_ANDROID_APP_ID" \
        --release-notes-file release_notes.txt \
        --groups "testers"
    echo "✅ Android distributed to app: $FIREBASE_ANDROID_APP_ID"
fi

echo ""
echo "🎉 Distribution complete!"
echo "================================"

# Step 5: Restore to staging if requested
if [ "$RESTORE_STAGING" = true ] && [ "$ENVIRONMENT" = "production" ]; then
    echo ""
    echo "🔄 Restoring environment to staging..."
    ./scripts/set_environment.sh staging
    echo "✅ Environment restored to staging"
fi

echo ""
echo "📋 Next steps:"
echo "   1. Check Firebase Console for distribution status"
echo "   2. Testers will receive notification"
echo "   3. Test the build thoroughly"
if [ "$ENVIRONMENT" = "production" ] && [ "$RESTORE_STAGING" = false ]; then
    echo "   4. ⚠️ Remember to restore isDEV = true if needed"
fi
