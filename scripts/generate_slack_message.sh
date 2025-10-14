#!/bin/bash

# Slack Message Generator
# Generates Slack-formatted message from release notes
# Usage: ./scripts/generate_slack_message.sh [environment] [platforms]

ENVIRONMENT=$1
PLATFORMS=$2
RELEASE_NOTES_FILE="release_notes.txt"
PUBSPEC_FILE="pubspec.yaml"
SLACK_DIR="slack_messages"

# Default values
ENVIRONMENT=${ENVIRONMENT:-staging}
PLATFORMS=${PLATFORMS:-"Android + iOS"}

# Get version from pubspec.yaml
CURRENT_VERSION=$(grep "^version:" "$PUBSPEC_FILE" | sed 's/version: //')
VERSION_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f1)
BUILD_PART=$(echo "$CURRENT_VERSION" | cut -d'+' -f2)

# Get date
DATE=$(date "+%Y-%m-%d")
DATE_FORMATTED=$(date "+%B %d, %Y")

# Uppercase first letter of environment
if [ "$ENVIRONMENT" = "staging" ]; then
    ENV_DISPLAY="Staging"
elif [ "$ENVIRONMENT" = "production" ]; then
    ENV_DISPLAY="Production"
else
    ENV_DISPLAY="$ENVIRONMENT"
fi

# Create slack_messages directory if it doesn't exist
mkdir -p "$SLACK_DIR"

# Output file
OUTPUT_FILE="$SLACK_DIR/release_v${VERSION_PART}_${DATE}_${ENVIRONMENT}.md"

# Check if release notes exist
if [ ! -f "$RELEASE_NOTES_FILE" ]; then
    echo "❌ Error: release_notes.txt not found"
    echo "Run ./scripts/generate_release_notes.sh first"
    exit 1
fi

# Read release notes and convert to Slack format
RELEASE_NOTES_CONTENT=$(cat "$RELEASE_NOTES_FILE")

# Convert release notes to Slack format
# Change ### 🐛 Fixed → ### 🐛 Bug Fixes
# Change ### ✨ Added → ### ✨ New Features
# Change ### 🔧 Changed → ### 🔧 Improvements
# Change - [BR-XXX] → • **[BR-XXX]**
# Change - → •
SLACK_NOTES=$(echo "$RELEASE_NOTES_CONTENT" | \
    sed '/^## v/d' | \
    sed 's/### 🐛 Fixed/### 🐛 Bug Fixes/' | \
    sed 's/### ✨ Added/### ✨ New Features/' | \
    sed 's/### 🔧 Changed/### 🔧 Improvements/' | \
    sed 's/^- \[\(BR-[0-9]*\)\]/• **[\1]**/' | \
    sed 's/^- \[\(FR-[0-9]*\)\]/• **[\1]**/' | \
    sed 's/^- /• /')

# Generate platform links based on platforms
if [[ "$PLATFORMS" == *"Android"* ]] && [[ "$PLATFORMS" == *"iOS"* ]]; then
    PLATFORM_LINKS="• Android: [View in Console](https://console.firebase.google.com/project/opaala-admin/appdistribution/app/android:1:439860070973:android:d340b84720043c7cba3854)
• iOS: [View in Console](https://console.firebase.google.com/project/opaala-admin/appdistribution/app/ios:1:439860070973:ios:e02068b4c2ff881aba3854)"
elif [[ "$PLATFORMS" == *"Android"* ]]; then
    PLATFORM_LINKS="• Android: [View in Console](https://console.firebase.google.com/project/opaala-admin/appdistribution/app/android:1:439860070973:android:d340b84720043c7cba3854)"
elif [[ "$PLATFORMS" == *"iOS"* ]]; then
    PLATFORM_LINKS="• iOS: [View in Console](https://console.firebase.google.com/project/opaala-admin/appdistribution/app/ios:1:439860070973:ios:e02068b4c2ff881aba3854)"
else
    PLATFORM_LINKS="• Check Firebase Console for distribution details"
fi

# Extract testing priorities from release notes (BR references)
TESTING_PRIORITIES=""
BR_LIST=$(echo "$RELEASE_NOTES_CONTENT" | grep -o 'BR-[0-9]*' | sort -u)
if [ -n "$BR_LIST" ]; then
    COUNTER=1
    while IFS= read -r br; do
        BR_DESC=$(echo "$RELEASE_NOTES_CONTENT" | grep "\[$br\]" | sed "s/.*\[$br\] //" | head -1)
        # Truncate description to first 80 chars for priority list
        BR_DESC_SHORT=$(echo "$BR_DESC" | cut -c 1-80)
        if [ ${#BR_DESC} -gt 80 ]; then
            BR_DESC_SHORT="${BR_DESC_SHORT}..."
        fi
        TESTING_PRIORITIES="${TESTING_PRIORITIES}${COUNTER}. Test ${BR_DESC_SHORT} (${br})
"
        COUNTER=$((COUNTER + 1))
    done <<< "$BR_LIST"
else
    TESTING_PRIORITIES="1. Smoke test all major features
2. Verify no regressions in core functionality"
fi

# Generate Slack message
cat > "$OUTPUT_FILE" <<EOF
🚀 **Opaala Admin App - New Release**

**Version:** v${VERSION_PART} (Build ${BUILD_PART})
**Environment:** $ENV_DISPLAY
**Platforms:** $PLATFORMS
**Date:** $DATE_FORMATTED

---

$SLACK_NOTES

---

### 📦 Distribution Details
**Firebase App Distribution:**
$PLATFORM_LINKS

**Testers Notified:** ✅ Emails sent

**Download:** Check your email for Firebase App Distribution link

---

**Testing Priority:**
$TESTING_PRIORITIES

cc: @qa-team @mobile-team
EOF

echo "✅ Slack message generated: $OUTPUT_FILE"
echo ""
echo "Preview:"
echo "========================================"
cat "$OUTPUT_FILE"
echo "========================================"
echo ""
echo "📋 Copy the content above and paste it into your Slack channel"
