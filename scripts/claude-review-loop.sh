#!/usr/bin/env bash
# claude-review-loop.sh — Iterative cross-review between Codex and Claude
#
# This script implements the review loop:
#   1. Send current diff to Claude for review
#   2. Output Claude's review for Codex to read and fix
#   3. After Codex fixes, re-send for approval
#
# Usage:
#   claude-review-loop.sh review     # Initial review
#   claude-review-loop.sh approve SESSION_ID  # Re-check after fixes

set -euo pipefail

ACTION="${1:-review}"
SESSION_ID="${2:-}"

if ! command -v claude &> /dev/null; then
  echo "ERROR: Claude Code CLI not found."
  exit 1
fi

case $ACTION in
  review)
    echo "=== Sending changes to Claude for review ==="
    DIFF=$(git diff HEAD 2>/dev/null || git diff 2>/dev/null)
    FILES=$(git diff --name-only HEAD 2>/dev/null || git diff --name-only 2>/dev/null)

    if [ -z "$FILES" ]; then
      echo "No changes to review."
      exit 0
    fi

    RESULT=$(claude -p "Review these changes critically. For each issue, state:
- SEVERITY (critical/warning/nit)
- LOCATION (file:line)
- PROBLEM (what's wrong)
- FIX (concrete suggestion)

After listing issues, give a VERDICT: APPROVE (ship it), REQUEST_CHANGES (must fix), or COMMENT (optional improvements).

Files: $FILES

$(git diff HEAD)" \
      --allowedTools "Read,Bash(git *)" \
      --output-format json 2>&1)

    SESSION_ID=$(echo "$RESULT" | jq -r '.session_id // empty' 2>/dev/null)
    REVIEW_TEXT=$(echo "$RESULT" | jq -r '.result // empty' 2>/dev/null)

    echo ""
    echo "=== Claude's Review ==="
    echo "$REVIEW_TEXT"
    echo ""
    echo "=== Session ID: $SESSION_ID ==="
    echo ""
    echo "After fixing issues, run:"
    echo "  claude-review-loop.sh approve $SESSION_ID"
    ;;

  approve)
    if [ -z "$SESSION_ID" ]; then
      echo "Usage: claude-review-loop.sh approve SESSION_ID"
      exit 1
    fi

    echo "=== Re-submitting to Claude for approval ==="
    RESULT=$(claude -p "I've addressed your review comments. Here's the updated diff. Please:
1. Check that each issue you raised has been fixed
2. Look for any new issues introduced by the fixes
3. Give a final VERDICT: APPROVE or REQUEST_CHANGES

$(git diff HEAD)" \
      --resume "$SESSION_ID" \
      --allowedTools "Read,Bash(git *)" \
      --output-format json 2>&1)

    REVIEW_TEXT=$(echo "$RESULT" | jq -r '.result // empty' 2>/dev/null)
    echo ""
    echo "=== Claude's Verdict ==="
    echo "$REVIEW_TEXT"
    ;;

  *)
    echo "Usage: claude-review-loop.sh [review|approve SESSION_ID]"
    exit 1
    ;;
esac
