#!/usr/bin/env bash
# claude-run.sh — Execute a Claude Code task and return structured output
#
# Usage:
#   claude-run.sh "task description"
#   claude-run.sh --background "task description"
#   claude-run.sh --resume SESSION_ID "follow-up prompt"
#   claude-run.sh --review                          # review current git diff
#   claude-run.sh --review --adversarial             # adversarial review
#   claude-run.sh --explain                          # explain the codebase
#   claude-run.sh --document                         # generate documentation
#   claude-run.sh --commit-msg                       # write commit message
#
# Environment:
#   ANTHROPIC_API_KEY    — required if not logged in via claude auth
#   CLAUDE_MODEL         — override model (default: claude-sonnet-4-6)
#   CLAUDE_ALLOWED_TOOLS — override tool permissions (default: Read,Edit,Bash)

set -euo pipefail

# ─── Defaults ──────────────────────────────────────────────────────────
BACKGROUND=false
RESUME_SESSION=""
MODE="task"  # task | review | explain | document | commit-msg
ADVERSARIAL=false
ALLOWED_TOOLS="${CLAUDE_ALLOWED_TOOLS:-Read,Edit,Bash}"
MODEL_FLAG=""
APPEND_PROMPT=""
BARE_FLAG=""
TASK=""

# ─── Parse arguments ───────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case $1 in
    --background)   BACKGROUND=true; shift ;;
    --resume)       RESUME_SESSION="$2"; shift 2 ;;
    --review)       MODE="review"; shift ;;
    --adversarial)  ADVERSARIAL=true; shift ;;
    --explain)      MODE="explain"; shift ;;
    --document)     MODE="document"; shift ;;
    --commit-msg)   MODE="commit-msg"; shift ;;
    --model)        MODEL_FLAG="--model $2"; shift 2 ;;
    --bare)         BARE_FLAG="--bare"; shift ;;
    --append)       APPEND_PROMPT="$2"; shift 2 ;;
    --tools)        ALLOWED_TOOLS="$2"; shift 2 ;;
    -*)             echo "Unknown flag: $1"; exit 1 ;;
    *)              TASK="$1"; shift ;;
  esac
done

# ─── Verify Claude Code CLI ───────────────────────────────────────────
if ! command -v claude &> /dev/null; then
  cat <<'EOF'
ERROR: Claude Code CLI not found.

Install it:
  npm install -g @anthropic/claude-code

Then authenticate:
  claude          # interactive login
  # OR
  export ANTHROPIC_API_KEY="sk-ant-..."

Docs: https://code.claude.com
EOF
  exit 1
fi

# ─── Build the prompt based on mode ───────────────────────────────────
case $MODE in
  review)
    DIFF=$(git diff HEAD 2>/dev/null || git diff 2>/dev/null || echo "")
    FILES=$(git diff --name-only HEAD 2>/dev/null || git diff --name-only 2>/dev/null || echo "")
    if [ -z "$FILES" ]; then
      echo "No changes to review."
      exit 0
    fi
    if [ "$ADVERSARIAL" = true ]; then
      TASK="You are a hostile code reviewer. Assume this code has bugs and find them.

For each issue found, provide:
- SEVERITY: critical / warning / nit
- FILE: exact file and line
- ISSUE: what's wrong
- FIX: concrete code fix
- IMPACT: what breaks in production if unfixed

Do not praise the code. Only report problems.

Changed files: $FILES

Diff:
$DIFF"
    else
      TASK="Review these code changes thoroughly:

1. CORRECTNESS: Logic bugs, edge cases, off-by-one errors
2. CLARITY: Is intent clear? Would another dev understand this in 6 months?
3. ARCHITECTURE: Does this fit existing patterns?
4. ERROR HANDLING: Are failures graceful and informative?
5. NAMING: Do names communicate purpose?
6. SECURITY: Any injection, auth, or data leak risks?

Changed files: $FILES

Diff:
$DIFF"
    fi
    ALLOWED_TOOLS="Read,Bash(git *)"
    ;;

  explain)
    TASK="Give me a developer's tour of this codebase:

1. What does this project do? (one paragraph)
2. Directory structure — what each part does
3. Execution flow — where does it start and how does a request flow through?
4. Key abstractions, patterns, and conventions
5. What would surprise a new contributor?
6. Dependencies and external services
7. Testing strategy

Read whatever files you need. Be specific with file paths."
    ALLOWED_TOOLS="Read,Bash(find *),Bash(git log *),Bash(ls *),Bash(wc *)"
    ;;

  document)
    TASK="Read this codebase and generate documentation:

1. Write/update README.md with project overview, setup, usage, and examples
2. For each public function/endpoint, ensure JSDoc or docstring comments exist
3. Create ARCHITECTURE.md explaining system design and data flow
4. Add inline comments only where intent is non-obvious

Write files directly. Match existing documentation style if present."
    ALLOWED_TOOLS="Read,Edit,Bash(find *),Bash(git *)"
    ;;

  commit-msg)
    TASK="Read the staged git changes and produce a commit message.

Rules:
- First line: imperative mood, under 72 characters, no period
- Blank line after first line
- Body: explain WHY not WHAT (the diff shows what)
- Reference any relevant issue numbers
- If changes span multiple concerns, consider suggesting they be split

Output ONLY the commit message text, nothing else."
    ALLOWED_TOOLS="Bash(git diff *),Bash(git log *),Bash(git status *),Read"
    ;;

  task)
    if [ -z "$TASK" ]; then
      echo "Usage: claude-run.sh [--mode] 'task description'"
      echo "Modes: --review, --explain, --document, --commit-msg"
      echo "Or provide a task directly: claude-run.sh 'fix the auth bug in src/auth.ts'"
      exit 1
    fi
    ;;
esac

# ─── Append extra context if provided ─────────────────────────────────
APPEND_FLAG=""
if [ -n "$APPEND_PROMPT" ]; then
  APPEND_FLAG="--append-system-prompt \"$APPEND_PROMPT\""
fi

# ─── Resume flag ──────────────────────────────────────────────────────
RESUME_FLAG=""
if [ -n "$RESUME_SESSION" ]; then
  RESUME_FLAG="--resume $RESUME_SESSION"
fi

# ─── Session log ──────────────────────────────────────────────────────
SESSION_LOG="${PWD}/.claude-sessions.log"
TIMESTAMP=$(date +%s)

# ─── Execute ──────────────────────────────────────────────────────────
if [ "$BACKGROUND" = true ]; then
  OUTPUT_FILE="/tmp/claude-code-${TIMESTAMP}.json"
  echo "Starting Claude Code in background..."
  echo "Output: $OUTPUT_FILE"

  eval claude $BARE_FLAG -p \"\$TASK\" \
    --allowedTools \"$ALLOWED_TOOLS\" \
    --output-format json \
    $MODEL_FLAG $RESUME_FLAG $APPEND_FLAG \
    > "$OUTPUT_FILE" 2>&1 &
  PID=$!

  echo "PID: $PID"
  echo "$(date -Iseconds) | PID:$PID | MODE:$MODE | BG" >> "$SESSION_LOG"

  echo "---"
  echo "Check: kill -0 $PID 2>/dev/null && echo 'Running' || echo 'Done'"
  echo "Result: cat $OUTPUT_FILE | jq -r '.result'"
  echo "Session: cat $OUTPUT_FILE | jq -r '.session_id'"
else
  RESULT=$(eval claude $BARE_FLAG -p \"\$TASK\" \
    --allowedTools \"$ALLOWED_TOOLS\" \
    --output-format json \
    $MODEL_FLAG $RESUME_FLAG $APPEND_FLAG \
    2>&1)

  # Extract and log session ID
  SESSION_ID=$(echo "$RESULT" | jq -r '.session_id // empty' 2>/dev/null || echo "")
  if [ -n "$SESSION_ID" ]; then
    echo "$(date -Iseconds) | $SESSION_ID | MODE:$MODE | FG" >> "$SESSION_LOG"
  fi

  # Output the full JSON result
  echo "$RESULT"
fi
