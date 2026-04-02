---
name: claude-code
description: "Call Claude Code from Codex to delegate tasks, get code reviews, architectural guidance, documentation, and cross-agent collaboration. Use when the user asks to get Claude's opinion, delegate to Claude, run a Claude review, pair with Claude, get architectural advice, generate documentation, refactor for readability, explain code, or any task that benefits from Claude's strengths in long-context reasoning, creative problem-solving, and clear communication. Also trigger on 'claude', 'anthropic', 'second opinion', 'pair program', 'cross-review', or 'explain this to me'."
---

# Claude Code for Codex

Call Claude Code directly from Codex to leverage Claude's strengths alongside yours. This isn't about replacing Codex — it's about knowing when Claude's abilities complement your own and using them together.

## When to Call Claude (and When Not To)

**Call Claude when:**
- You need architectural or design guidance (Claude excels at big-picture thinking)
- You want a code review with a different perspective (Claude catches different classes of issues than you do)
- You need clear documentation, explanations, or teaching material
- You're refactoring for readability and naming (Claude has strong aesthetic judgment)
- You need creative problem-solving or API design
- You want to understand a large, unfamiliar codebase quickly (Claude's long-context window)
- You need a PR description, commit message, or changelog entry that communicates well

**Don't call Claude when:**
- You're doing pure algorithmic optimization (that's your strength with gpt-5.3-codex)
- The task is simple and bounded (just do it yourself)
- You need mathematical proof or formal verification (your reasoning chains are deeper)
- You're generating exhaustive test cases (you're more systematic at this)

## Prerequisites

Claude Code CLI must be installed and authenticated on this machine:

```bash
# Check installation
which claude && claude --version
```

If not installed, tell the user:
```
Claude Code is required. Install it following: https://code.claude.com/docs/en/getting-started
Then authenticate with: claude (follow the login flow)
Or set ANTHROPIC_API_KEY in your environment.
```

## Core Workflows

### 1. Code Review by Claude

Send your changes to Claude for review. Claude catches different things than you do — it's particularly good at spotting naming issues, unclear intent, missing error handling narratives, and architectural inconsistencies.

```bash
DIFF=$(git diff HEAD)
FILES=$(git diff --name-only HEAD)

claude -p "Review these code changes. Focus on:
1. Is the intent clear from reading the code? Would another developer understand why, not just what?
2. Error handling: are failure modes handled gracefully with useful messages?
3. Naming: do function/variable names communicate their purpose?
4. Architecture: does this change fit the existing patterns, or does it introduce inconsistency?
5. Missing cases: what scenarios weren't considered?

Changed files: $FILES

Diff:
$DIFF" \
  --allowedTools "Read,Bash(git *)" \
  --output-format json 2>&1
```

Parse the result:
```bash
# Extract just the review text
echo "$RESULT" | jq -r '.result'
```

For **adversarial review** (Claude tries to break the code):
```bash
claude -p "You are a hostile code reviewer. Assume this code has bugs and find them. Be specific — reference exact lines, propose concrete fixes, and explain what would break in production.

$(git diff HEAD)" \
  --allowedTools "Read,Bash(git *)" \
  --output-format json 2>&1
```

### 2. Architectural Consultation

Before implementing a complex feature, ask Claude to think through the architecture. Claude is particularly good at considering how a change fits into the broader system.

```bash
claude -p "I'm about to implement the following in this codebase:

TASK: [describe what you're building]

Before I write code, I need you to:
1. Read the relevant parts of the codebase to understand current patterns
2. Propose an architecture that fits those patterns
3. Identify the 3 most important design decisions and their tradeoffs
4. Flag any existing code that should be refactored as part of this change
5. Suggest what NOT to do — common mistakes for this type of change

Be opinionated. I want your best recommendation, not a menu of options." \
  --allowedTools "Read,Bash(find *),Bash(git *)" \
  --output-format json 2>&1
```

### 3. Task Delegation

Hand off a bounded subtask to Claude. This works best for tasks that play to Claude's strengths: writing clear code with good naming, creating documentation, designing APIs, or refactoring for readability.

```bash
claude -p "[SPECIFIC TASK WITH CLEAR SUCCESS CRITERIA]" \
  --allowedTools "Read,Edit,Bash" \
  --output-format json 2>&1
```

**Important delegation principles:**
- Give Claude specific files and clear boundaries
- State what "done" looks like
- If Claude needs to run commands, explicitly allow them with `--allowedTools`
- Capture the session ID from the JSON output for potential continuation

```bash
# Capture session for follow-up
SESSION_ID=$(echo "$RESULT" | jq -r '.session_id')
# Continue the conversation later:
claude -p "Now add tests for what you just wrote" --resume "$SESSION_ID" --output-format json
```

### 4. Documentation Generation

Claude writes excellent documentation because it can read the code and explain it from a human perspective. Use this for READMEs, API docs, inline comments, and architecture decision records.

```bash
claude -p "Read the codebase and generate comprehensive documentation:

1. README.md — project overview, setup instructions, usage examples
2. For each public API endpoint/function, write JSDoc/docstring comments
3. Create an ARCHITECTURE.md explaining how the system fits together

Write the documentation directly to files." \
  --allowedTools "Read,Edit,Bash(find *),Bash(git *)" \
  --output-format json 2>&1
```

### 5. Refactoring for Clarity

Claude has strong intuition for readable code — good names, clear structure, and self-documenting patterns. Delegate refactoring for readability while you handle performance optimization.

```bash
claude -p "Refactor the following files for readability and clarity. Do NOT change behavior — only improve:
- Variable and function names (make them self-documenting)
- Code organization (extract functions, reduce nesting)
- Comments (add where intent isn't obvious, remove where code speaks for itself)
- Error messages (make them actionable)

Files: [FILE LIST]" \
  --allowedTools "Read,Edit" \
  --output-format json 2>&1
```

### 6. Cross-Review Loop

The most powerful pattern: iterative review between both agents.

**Codex writes → Claude reviews → Codex fixes → Claude approves:**

```bash
# Step 1: You (Codex) already wrote the code

# Step 2: Send to Claude for review
REVIEW=$(claude -p "Review the git diff for bugs, clarity issues, and architectural concerns. Be specific. $(git diff HEAD)" \
  --allowedTools "Read,Bash(git *)" \
  --output-format json 2>&1)

REVIEW_TEXT=$(echo "$REVIEW" | jq -r '.result')
REVIEW_SESSION=$(echo "$REVIEW" | jq -r '.session_id')

# Step 3: Read Claude's review and fix issues
# (Codex reads $REVIEW_TEXT and makes fixes)

# Step 4: Send back for approval
APPROVAL=$(claude -p "I've addressed your review comments. Check the new diff and confirm the issues are resolved: $(git diff HEAD)" \
  --resume "$REVIEW_SESSION" \
  --output-format json 2>&1)
```

**Claude writes → Codex reviews:**
```bash
# Step 1: Delegate implementation to Claude
IMPL=$(claude -p "[TASK]" \
  --allowedTools "Read,Edit,Bash" \
  --output-format json 2>&1)

# Step 2: You (Codex) review Claude's changes
# Read the diff and analyze it with your strengths:
# - Correctness proofs
# - Edge case exhaustiveness
# - Performance analysis
```

### 7. Codebase Explanation

When you encounter an unfamiliar codebase, Claude can read a lot of it at once and give you a guided tour.

```bash
claude -p "I'm new to this codebase. Give me a developer's tour:
1. What does this project do? (one paragraph)
2. How is it structured? (directory layout and what each part does)
3. Where does execution start? Trace the main flow.
4. What are the key abstractions and patterns?
5. What would surprise a new contributor?
6. What's the testing strategy?

Read whatever files you need." \
  --allowedTools "Read,Bash(find *),Bash(git log *),Bash(wc *)" \
  --output-format json 2>&1
```

### 8. Commit and PR Messages

Claude writes clear, human-readable commit messages and PR descriptions because it understands narrative structure.

```bash
claude -p "Read the staged git changes and write:
1. A concise commit message (imperative mood, <72 chars first line, body explaining why not what)
2. A PR description with: summary, what changed, why, testing done, and any risks

Output as JSON with fields: commit_message, pr_title, pr_body" \
  --allowedTools "Bash(git diff *),Bash(git log *),Bash(git status *),Read" \
  --output-format json \
  --json-schema '{"type":"object","properties":{"commit_message":{"type":"string"},"pr_title":{"type":"string"},"pr_body":{"type":"string"}},"required":["commit_message","pr_title","pr_body"]}' \
  2>&1
```

### 9. Parallel Work

Split a task so you and Claude work simultaneously on different parts.

```bash
# Start Claude on its part (background)
claude -p "[CLAUDE'S SUBTASK — e.g., write the API documentation and client SDK]" \
  --allowedTools "Read,Edit,Bash" \
  --output-format json > /tmp/claude-output.json 2>&1 &
CLAUDE_PID=$!

# You (Codex) work on your part simultaneously
# ...

# Check if Claude is done
kill -0 $CLAUDE_PID 2>/dev/null && echo "Claude still working" || echo "Claude done"

# Read Claude's output when ready
cat /tmp/claude-output.json | jq -r '.result'
```

### 10. Auto-Escalation to Claude

Recognize when to call Claude automatically:

- **You've attempted a refactor 2+ times and the code still reads poorly** → delegate to Claude for naming/structure
- **You need to explain a change to a non-technical stakeholder** → Claude writes better for mixed audiences
- **The codebase is large and you need a mental model before diving in** → Claude's codebase tour
- **A PR needs a clear description** → Claude writes narrative better
- **You're unsure about API ergonomics** → Claude has strong DX intuition

When escalating, tell the user:
> "I think Claude's [writing/design/explanation] skills would help here. Delegating this part."

## Session Management

Every `claude -p --output-format json` call returns a `session_id`. Store these for:

```bash
# Continue a conversation
claude -p "Follow up on that" --resume "$SESSION_ID"

# Log sessions for the project
echo "$(date -Iseconds) | $SESSION_ID | $TASK_DESCRIPTION" >> .claude-sessions.log
```

## Error Handling

```bash
# Check if Claude Code is available
if ! command -v claude &> /dev/null; then
  echo "Claude Code CLI not found. Install: https://code.claude.com"
  exit 1
fi

# Handle API errors
RESULT=$(claude -p "$PROMPT" --output-format json 2>&1)
if echo "$RESULT" | jq -e '.is_error' > /dev/null 2>&1; then
  echo "Claude error: $(echo "$RESULT" | jq -r '.error_message // .result')"
  # Retry or fall back
fi

# Timeout handling for long tasks
timeout 300 claude -p "$PROMPT" --output-format json 2>&1 || echo "Claude timed out after 5 minutes"
```

## Configuration Tips

For faster execution in CI/scripted contexts:
```bash
# Bare mode: skip hooks, plugins, MCP discovery
claude --bare -p "$PROMPT" --allowedTools "Read,Edit,Bash"

# Specific model (if using API key)
claude -p "$PROMPT" --model claude-sonnet-4-6
```

For custom instructions:
```bash
# Add context about the codebase
claude -p "$PROMPT" \
  --append-system-prompt "This is a Next.js project using Prisma ORM. Follow existing patterns."
```
