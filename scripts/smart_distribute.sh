#!/bin/bash

# Smart Distribution Orchestrator
# Intelligently determines version bump, generates release notes, distributes, and creates Slack message
# Usage: ./scripts/smart_distribute.sh [environment] [platform_flags]
#
# Examples:
#   ./scripts/smart_distribute.sh staging
#   ./scripts/smart_distribute.sh staging --android
#   ./scripts/smart_distribute.sh production --restore-staging
#   ./scripts/smart_distribute.sh staging --android --ios

set -e

ENVIRONMENT=$1
shift  # Remove first argument, rest are platform flags

# Default to staging
ENVIRONMENT=${ENVIRONMENT:-staging}

# Determine platform flags
PLATFORM_FLAGS="$@"
PLATFORMS="Android + iOS"  # Default

if [[ "$PLATFORM_FLAGS" == *"--android"* ]] && [[ "$PLATFORM_FLAGS" != *"--ios"* ]]; then
    PLATFORMS="Android"
elif [[ "$PLATFORM_FLAGS" == *"--ios"* ]] && [[ "$PLATFORM_FLAGS" != *"--android"* ]]; then
    PLATFORMS="iOS"
fi

echo "🤖 Smart Distribution System"
echo "===================================="
echo "Environment: $ENVIRONMENT"
echo "Platforms: $PLATFORMS"
echo ""

# Step 1: Analyze commits
echo "📊 Step 1/5: Analyzing commits..."
ANALYSIS=$(./scripts/analyze_commits.sh)

# Extract bump type and new version
BUMP_TYPE=$(echo "$ANALYSIS" | grep '"bump_type"' | cut -d'"' -f4)
NEW_VERSION=$(echo "$ANALYSIS" | grep '"new_version"' | cut -d'"' -f4)
CURRENT_VERSION=$(echo "$ANALYSIS" | grep '"current_version"' | cut -d'"' -f4)
COMMIT_COUNT=$(echo "$ANALYSIS" | grep '"commit_count"' | grep -oE '[0-9]+')
BR_COUNT=$(echo "$ANALYSIS" | grep '"br_refs"' | grep -o 'BR-[0-9]*' | wc -l | tr -d ' ')
FEAT_COUNT=$(echo "$ANALYSIS" | grep '"feat_count"' | grep -oE '[0-9]+')

echo "✅ Analysis complete"
echo "   Current version: $CURRENT_VERSION"
echo "   New version: $NEW_VERSION"
echo "   Bump type: $BUMP_TYPE"
echo "   Commits analyzed: $COMMIT_COUNT"
echo "   Bug fixes: $BR_COUNT"
echo "   New features: $FEAT_COUNT"
echo ""

# Step 2: Generate release notes
echo "📝 Step 2/5: Generating release notes..."
./scripts/generate_release_notes.sh > /dev/null
echo "✅ Release notes generated"
echo ""

# Step 3: Bump version
echo "📦 Step 3/5: Bumping version..."
./scripts/bump_version.sh "$BUMP_TYPE"
echo "✅ Version bumped: $CURRENT_VERSION → $NEW_VERSION"
echo ""

# Step 4: Distribute
echo "🚀 Step 4/5: Distributing to Firebase..."
echo "Running: ./scripts/distribute_firebase.sh $ENVIRONMENT $PLATFORM_FLAGS --skip-version --skip-notes"
echo ""

if ./scripts/distribute_firebase.sh "$ENVIRONMENT" $PLATFORM_FLAGS --skip-version --skip-notes; then
    echo ""
    echo "✅ Distribution successful!"
    echo ""

    # Step 5: Generate Slack message
    echo "💬 Step 5/5: Generating Slack message..."
    ./scripts/generate_slack_message.sh "$ENVIRONMENT" "$PLATFORMS" > /dev/null
    echo "✅ Slack message generated"
    echo ""

    echo "===================================="
    echo "✨ Smart Distribution Complete!"
    echo "===================================="
    echo ""
    echo "📋 Next steps:"
    echo "1. Check slack_messages/ directory for the Slack message"
    echo "2. Copy and paste the message into your Slack channel"
    echo "3. Commit the version bump and release notes:"
    echo "   git add pubspec.yaml release_notes.txt"
    echo "   git commit -m \"Opaala Admin App - $NEW_VERSION\""
    echo "   git push"
    echo ""
else
    echo ""
    echo "❌ Distribution failed"
    echo "Version was bumped but distribution did not complete."
    echo "You may need to revert the version bump manually."
    exit 1
fi
