#!/bin/bash

# Script to update release notes interactively
# Usage: ./scripts/update_release_notes.sh [environment]

set -e

ENVIRONMENT=$1
RELEASE_NOTES_FILE="release_notes.txt"
PUBSPEC_FILE="pubspec.yaml"

# Get current version
CURRENT_VERSION=$(grep "^version:" "$PUBSPEC_FILE" | sed 's/version: //')

echo "📝 Release Notes Editor"
echo "======================="
echo "Environment: ${ENVIRONMENT:-staging}"
echo "Version: $CURRENT_VERSION"
echo ""
echo "Current release notes:"
echo "----------------------"
if [ -f "$RELEASE_NOTES_FILE" ]; then
    cat "$RELEASE_NOTES_FILE"
    echo ""
    echo "----------------------"
else
    echo "(No release notes file found)"
    echo "----------------------"
fi
echo ""

# Prompt for release notes
echo "Enter new release notes (or press Enter to edit in \$EDITOR):"
read -p "> " INLINE_NOTES

if [ -z "$INLINE_NOTES" ]; then
    # Open in editor
    EDITOR_CMD=${EDITOR:-nano}
    echo "Opening $EDITOR_CMD..."

    # Create temp file with template
    TEMP_FILE=$(mktemp)
    cat > "$TEMP_FILE" <<EOF
# Release Notes for v$CURRENT_VERSION (${ENVIRONMENT:-staging})
# Lines starting with # will be removed
# Write your release notes below:

EOF

    if [ -f "$RELEASE_NOTES_FILE" ]; then
        cat "$RELEASE_NOTES_FILE" >> "$TEMP_FILE"
    fi

    # Open editor
    $EDITOR_CMD "$TEMP_FILE"

    # Remove comment lines and save
    grep -v "^#" "$TEMP_FILE" | sed '/^$/d' > "$RELEASE_NOTES_FILE"
    rm "$TEMP_FILE"
else
    # Use inline notes
    echo "$INLINE_NOTES" > "$RELEASE_NOTES_FILE"
fi

echo ""
echo "✅ Release notes updated!"
echo ""
echo "New release notes:"
echo "----------------------"
cat "$RELEASE_NOTES_FILE"
echo "----------------------"
