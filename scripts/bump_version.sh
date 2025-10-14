#!/bin/bash

# Script to bump version in pubspec.yaml
# Usage: ./scripts/bump_version.sh [major|minor|patch|build]

set -e

BUMP_TYPE=$1
PUBSPEC_FILE="pubspec.yaml"

if [ -z "$BUMP_TYPE" ]; then
    echo "❌ Error: Bump type not specified"
    echo "Usage: ./scripts/bump_version.sh [major|minor|patch|build]"
    echo ""
    echo "Examples:"
    echo "  major: 2.6.0+215 → 3.0.0+216"
    echo "  minor: 2.6.0+215 → 2.7.0+216"
    echo "  patch: 2.6.0+215 → 2.6.1+216"
    echo "  build: 2.6.0+215 → 2.6.0+216"
    exit 1
fi

if [ ! -f "$PUBSPEC_FILE" ]; then
    echo "❌ Error: pubspec.yaml not found"
    exit 1
fi

# Extract current version
CURRENT_VERSION=$(grep "^version:" "$PUBSPEC_FILE" | sed 's/version: //')
VERSION_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f1)
BUILD_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f2)

MAJOR=$(echo "$VERSION_PART" | cut -d'.' -f1)
MINOR=$(echo "$VERSION_PART" | cut -d'.' -f2)
PATCH=$(echo "$VERSION_PART" | cut -d'.' -f3)

echo "📝 Current version: $CURRENT_VERSION"
echo "   Major: $MAJOR, Minor: $MINOR, Patch: $PATCH, Build: $BUILD_PART"
echo ""

# Calculate new version
case $BUMP_TYPE in
    major)
        NEW_MAJOR=$((MAJOR + 1))
        NEW_MINOR=0
        NEW_PATCH=0
        NEW_BUILD=$((BUILD_PART + 1))
        ;;
    minor)
        NEW_MAJOR=$MAJOR
        NEW_MINOR=$((MINOR + 1))
        NEW_PATCH=0
        NEW_BUILD=$((BUILD_PART + 1))
        ;;
    patch)
        NEW_MAJOR=$MAJOR
        NEW_MINOR=$MINOR
        NEW_PATCH=$((PATCH + 1))
        NEW_BUILD=$((BUILD_PART + 1))
        ;;
    build)
        NEW_MAJOR=$MAJOR
        NEW_MINOR=$MINOR
        NEW_PATCH=$PATCH
        NEW_BUILD=$((BUILD_PART + 1))
        ;;
    *)
        echo "❌ Error: Invalid bump type '$BUMP_TYPE'"
        echo "Valid options: major, minor, patch, build"
        exit 1
        ;;
esac

NEW_VERSION="${NEW_MAJOR}.${NEW_MINOR}.${NEW_PATCH}+${NEW_BUILD}"

echo "🚀 Bumping version: $CURRENT_VERSION → $NEW_VERSION"
echo ""

# Update pubspec.yaml
sed -i '' "s/^version: .*/version: $NEW_VERSION/" "$PUBSPEC_FILE"

echo "✅ Version bumped successfully!"
echo "   New version: $NEW_VERSION"
echo ""
echo "📋 Next steps:"
echo "   1. Update release_notes.txt with changes"
echo "   2. Commit the version bump"
echo "   3. Run distribution command"
