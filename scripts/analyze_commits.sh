#!/bin/bash

# Commit Analysis Script
# Analyzes git commits since last version to determine version bump and extract changes
# Usage: ./scripts/analyze_commits.sh [since_commit]

set -e

SINCE_COMMIT=$1
PUBSPEC_FILE="pubspec.yaml"

# Get current version
CURRENT_VERSION=$(grep "^version:" "$PUBSPEC_FILE" | sed 's/version: //')

# If no since_commit provided, try to find last version tag or use last 50 commits
if [ -z "$SINCE_COMMIT" ]; then
    # Try to find last version tag
    LAST_TAG=$(git describe --tags --abbrev=0 2>/dev/null || echo "")

    if [ -n "$LAST_TAG" ]; then
        SINCE_COMMIT="$LAST_TAG"
    else
        # Use commit from 7 days ago or HEAD~50
        SINCE_COMMIT=$(git log --since="7 days ago" --format="%H" | tail -1)
        if [ -z "$SINCE_COMMIT" ]; then
            SINCE_COMMIT="HEAD~50"
        fi
    fi
fi

# Get commits since reference
COMMITS=$(git log --format="%h|%s|%b" "$SINCE_COMMIT..HEAD" 2>/dev/null || git log --format="%h|%s|%b" -50)

if [ -z "$COMMITS" ]; then
    echo "ERROR: No commits found since $SINCE_COMMIT"
    exit 1
fi

# Initialize counters
FEAT_COUNT=0
FIX_COUNT=0
BREAKING_COUNT=0
REFACTOR_COUNT=0
DOCS_COUNT=0
CHORE_COUNT=0

# Arrays to store details
FEAT_COMMITS=()
FIX_COMMITS=()
BREAKING_COMMITS=()
REFACTOR_COMMITS=()
DOCS_COMMITS=()

# BR/FR references
BR_REFS=()
FR_REFS=()

# Parse commits
while IFS='|' read -r hash subject body; do
    # Check for breaking changes
    if echo "$subject $body" | grep -qi "BREAKING CHANGE"; then
        ((BREAKING_COUNT++))
        BREAKING_COMMITS+=("$hash|$subject")
    fi

    # Check commit type
    if echo "$subject" | grep -qiE "^feat(\(|:)"; then
        ((FEAT_COUNT++))
        FEAT_COMMITS+=("$hash|$subject")
    elif echo "$subject" | grep -qiE "^fix(\(|:)"; then
        ((FIX_COUNT++))
        FIX_COMMITS+=("$hash|$subject")
    elif echo "$subject" | grep -qiE "^refactor(\(|:)"; then
        ((REFACTOR_COUNT++))
        REFACTOR_COMMITS+=("$hash|$subject")
    elif echo "$subject" | grep -qiE "^docs(\(|:)"; then
        ((DOCS_COUNT++))
        DOCS_COMMITS+=("$hash|$subject")
    elif echo "$subject" | grep -qiE "^chore(\(|:)"; then
        ((CHORE_COUNT++))
    fi

    # Extract BR-XXX references
    while IFS= read -r ref; do
        if [[ ! " ${BR_REFS[@]} " =~ " ${ref} " ]]; then
            BR_REFS+=("$ref")
        fi
    done < <(echo "$subject $body" | grep -oE "BR-[0-9]{3,}" | sort -u)

    # Extract FR-XXX references
    while IFS= read -r ref; do
        if [[ ! " ${FR_REFS[@]} " =~ " ${ref} " ]]; then
            FR_REFS+=("$ref")
        fi
    done < <(echo "$subject $body" | grep -oE "FR-[0-9]{3,}" | sort -u)

done <<< "$COMMITS"

# Determine version bump type
BUMP_TYPE="build"
if [ $BREAKING_COUNT -gt 0 ]; then
    BUMP_TYPE="major"
elif [ $FEAT_COUNT -gt 0 ]; then
    BUMP_TYPE="minor"
elif [ $FIX_COUNT -gt 0 ]; then
    BUMP_TYPE="patch"
fi

# Calculate new version
VERSION_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f1)
BUILD_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f2)
MAJOR=$(echo "$VERSION_PART" | cut -d'.' -f1)
MINOR=$(echo "$VERSION_PART" | cut -d'.' -f2)
PATCH=$(echo "$VERSION_PART" | cut -d'.' -f3)

case $BUMP_TYPE in
    major)
        NEW_VERSION="$((MAJOR + 1)).0.0+$((BUILD_PART + 1))"
        ;;
    minor)
        NEW_VERSION="${MAJOR}.$((MINOR + 1)).0+$((BUILD_PART + 1))"
        ;;
    patch)
        NEW_VERSION="${MAJOR}.${MINOR}.$((PATCH + 1))+$((BUILD_PART + 1))"
        ;;
    build)
        NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+$((BUILD_PART + 1))"
        ;;
esac

# Get commit range
FIRST_COMMIT=$(echo "$COMMITS" | tail -1 | cut -d'|' -f1)
LAST_COMMIT=$(git rev-parse --short HEAD)
COMMIT_RANGE="${FIRST_COMMIT}...${LAST_COMMIT}"
COMMIT_COUNT=$(echo "$COMMITS" | wc -l | tr -d ' ')

# Output JSON-like structure for easy parsing
cat <<EOF
{
  "current_version": "$CURRENT_VERSION",
  "new_version": "$NEW_VERSION",
  "bump_type": "$BUMP_TYPE",
  "commit_range": "$COMMIT_RANGE",
  "commit_count": $COMMIT_COUNT,
  "breaking_count": $BREAKING_COUNT,
  "feat_count": $FEAT_COUNT,
  "fix_count": $FIX_COUNT,
  "refactor_count": $REFACTOR_COUNT,
  "docs_count": $DOCS_COUNT,
  "br_refs": [$(printf '"%s",' "${BR_REFS[@]}" | sed 's/,$//')],
  "fr_refs": [$(printf '"%s",' "${FR_REFS[@]}" | sed 's/,$//')],
  "feat_commits": [
$(for commit in "${FEAT_COMMITS[@]}"; do
    hash=$(echo "$commit" | cut -d'|' -f1)
    subject=$(echo "$commit" | cut -d'|' -f2-)
    echo "    {\"hash\": \"$hash\", \"subject\": \"$subject\"},"
done | sed '$ s/,$//')
  ],
  "fix_commits": [
$(for commit in "${FIX_COMMITS[@]}"; do
    hash=$(echo "$commit" | cut -d'|' -f1)
    subject=$(echo "$commit" | cut -d'|' -f2-)
    echo "    {\"hash\": \"$hash\", \"subject\": \"$subject\"},"
done | sed '$ s/,$//')
  ],
  "refactor_commits": [
$(for commit in "${REFACTOR_COMMITS[@]}"; do
    hash=$(echo "$commit" | cut -d'|' -f1)
    subject=$(echo "$commit" | cut -d'|' -f2-)
    echo "    {\"hash\": \"$hash\", \"subject\": \"$subject\"},"
done | sed '$ s/,$//')
  ],
  "docs_commits": [
$(for commit in "${DOCS_COMMITS[@]}"; do
    hash=$(echo "$commit" | cut -d'|' -f1)
    subject=$(echo "$commit" | cut -d'|' -f2-)
    echo "    {\"hash\": \"$hash\", \"subject\": \"$subject\"},"
done | sed '$ s/,$//')
  ]
}
EOF
