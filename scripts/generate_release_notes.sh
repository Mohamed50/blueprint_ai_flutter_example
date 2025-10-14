#!/bin/bash

# Release Notes Generator
# Generates release notes from git commits and brief references
# Usage: ./scripts/generate_release_notes.sh [since_commit]

# Note: set -e is not used here because grep commands can return non-zero exit codes
# when patterns don't match, which is expected behavior for this script

SINCE_COMMIT=$1
OUTPUT_FILE="release_notes.txt"
BLOCKERS_FILE="ai/session/BLOCKERS.md"

# Run commit analysis
ANALYSIS=$(./scripts/analyze_commits.sh "$SINCE_COMMIT")

# Extract values from analysis
NEW_VERSION=$(echo "$ANALYSIS" | grep '"new_version"' | cut -d'"' -f4)
BUMP_TYPE=$(echo "$ANALYSIS" | grep '"bump_type"' | cut -d'"' -f4)
BR_REFS=($(echo "$ANALYSIS" | grep '"br_refs"' | sed 's/.*\[//;s/\].*//' | tr ',' '\n' | tr -d '"' | grep -E '^BR-[0-9]+$'))
FR_REFS=($(echo "$ANALYSIS" | grep '"fr_refs"' | sed 's/.*\[//;s/\].*//' | tr ',' '\n' | tr -d '"' | grep -E '^FR-[0-9]+$'))
FIX_COUNT=$(echo "$ANALYSIS" | grep '"fix_count"' | grep -oE '[0-9]+' | head -1)
FIX_COUNT=${FIX_COUNT:-0}
FEAT_COUNT=$(echo "$ANALYSIS" | grep '"feat_count"' | grep -oE '[0-9]+' | head -1)
FEAT_COUNT=${FEAT_COUNT:-0}
REFACTOR_COUNT=$(echo "$ANALYSIS" | grep '"refactor_count"' | grep -oE '[0-9]+' | head -1)
REFACTOR_COUNT=${REFACTOR_COUNT:-0}
DOCS_COUNT=$(echo "$ANALYSIS" | grep '"docs_count"' | grep -oE '[0-9]+' | head -1)
DOCS_COUNT=${DOCS_COUNT:-0}

# Get date
DATE=$(date "+%Y-%m-%d")
DATE_FORMATTED=$(date "+%B %d, %Y")

# Start building release notes
cat > "$OUTPUT_FILE" <<EOF
## v${NEW_VERSION%+*} - $DATE
EOF

# Fixed section (from BR references and fix commits)
if [ $FIX_COUNT -gt 0 ] || [ ${#BR_REFS[@]} -gt 0 ]; then
    echo "" >> "$OUTPUT_FILE"
    echo "### 🐛 Fixed" >> "$OUTPUT_FILE"

    # Process BR references first
    BR_PROCESSED=false
    for br in "${BR_REFS[@]}"; do
        BR_PROCESSED=true
        # Try to get description from BLOCKERS.md
        if [ -f "$BLOCKERS_FILE" ]; then
            BRIEF_SECTION=$(sed -n "/### .*${br}:/,/^###/p" "$BLOCKERS_FILE" || echo "")

            if [ -n "$BRIEF_SECTION" ]; then
                # Extract line after **Issue:**
                ISSUE_DESC=$(echo "$BRIEF_SECTION" | grep -A 1 "^\*\*Issue:\*\*" | tail -1 | sed 's/^[[:space:]]*//' || echo "")

                if [ -n "$ISSUE_DESC" ] && [ "$ISSUE_DESC" != "**Issue:**" ]; then
                    echo "- [$br] $ISSUE_DESC" >> "$OUTPUT_FILE"
                    continue
                fi
            fi
        fi

        # Fallback: Generic message
        echo "- [$br] Bug fix" >> "$OUTPUT_FILE"
    done

    # If no BR references, show fix commit messages
    if [ "$BR_PROCESSED" = false ] && [ $FIX_COUNT -gt 0 ]; then
        # Extract fix commit subjects from analysis
        FIX_SUBJECTS=$(echo "$ANALYSIS" | grep -A 100 '"fix_commits"' | grep '"subject"' | sed 's/.*"subject": "\([^"]*\)".*/\1/')

        if [ -n "$FIX_SUBJECTS" ]; then
            echo "$FIX_SUBJECTS" | while IFS= read -r subject; do
                # Remove "fix: " or "fix():" prefix
                CLEAN_SUBJECT=$(echo "$subject" | sed 's/^fix[^:]*: //')
                echo "- $CLEAN_SUBJECT" >> "$OUTPUT_FILE"
            done
        fi
    fi
fi

# Added section (from feat commits)
if [ $FEAT_COUNT -gt 0 ]; then
    echo "" >> "$OUTPUT_FILE"
    echo "### ✨ Added" >> "$OUTPUT_FILE"

    # Extract feat commit subjects from analysis
    FEAT_SUBJECTS=$(echo "$ANALYSIS" | grep -A 100 '"feat_commits"' | grep '"subject"' | sed 's/.*"subject": "\([^"]*\)".*/\1/')

    if [ -n "$FEAT_SUBJECTS" ]; then
        echo "$FEAT_SUBJECTS" | while IFS= read -r subject; do
            # Remove "feat: " or "feat():" prefix
            CLEAN_SUBJECT=$(echo "$subject" | sed 's/^feat[^:]*: //')
            echo "- $CLEAN_SUBJECT" >> "$OUTPUT_FILE"
        done
    else
        echo "- New feature added" >> "$OUTPUT_FILE"
    fi
fi

# Changed section (from refactor commits)
if [ $REFACTOR_COUNT -gt 0 ]; then
    echo "" >> "$OUTPUT_FILE"
    echo "### 🔧 Changed" >> "$OUTPUT_FILE"

    # Extract refactor commit subjects from analysis
    REFACTOR_SUBJECTS=$(echo "$ANALYSIS" | grep -A 100 '"refactor_commits"' | grep '"subject"' | sed 's/.*"subject": "\([^"]*\)".*/\1/')

    if [ -n "$REFACTOR_SUBJECTS" ]; then
        echo "$REFACTOR_SUBJECTS" | while IFS= read -r subject; do
            # Remove "refactor: " or "refactor():" prefix
            CLEAN_SUBJECT=$(echo "$subject" | sed 's/^refactor[^:]*: //')
            echo "- $CLEAN_SUBJECT" >> "$OUTPUT_FILE"
        done
    else
        echo "- Code improvements and refactoring" >> "$OUTPUT_FILE"
    fi
fi

# Documentation section not included in release notes (too verbose)

echo "" >> "$OUTPUT_FILE"
echo "✅ Release notes generated: $OUTPUT_FILE"
echo ""
echo "Preview:"
echo "========================================"
cat "$OUTPUT_FILE"
echo "========================================"
