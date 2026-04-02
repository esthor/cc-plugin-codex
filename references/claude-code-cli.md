# Claude Code CLI Reference

## Core Usage

```bash
# Non-interactive (headless) mode
claude -p "prompt" [options]

# Bare mode (skip hooks, plugins, MCP — fastest for scripted calls)
claude --bare -p "prompt" [options]
```

## Output Formats

| Format | Flag | Use Case |
|--------|------|----------|
| Plain text | `--output-format text` (default) | Human-readable output |
| JSON | `--output-format json` | Structured data with session_id, result, metadata |
| Stream JSON | `--output-format stream-json` | Real-time token streaming |

JSON response fields:
- `result` — Claude's text response
- `session_id` — for resuming conversations
- `is_error` — boolean, check for failures
- `structured_output` — when using `--json-schema`

## Structured Output

```bash
claude -p "Extract data" \
  --output-format json \
  --json-schema '{"type":"object","properties":{...},"required":[...]}'
```

The schema-conformant result appears in `structured_output` (not `result`).

## Tool Permissions

```bash
--allowedTools "Read,Edit,Bash"           # Allow specific tools
--allowedTools "Bash(git *)"              # Allow specific commands (prefix match)
--allowedTools "Read,Edit,Bash(git *),Bash(npm *)"  # Combined
```

Permission rule syntax uses prefix matching with `*`. The space before `*` matters:
- `Bash(git diff *)` — matches `git diff HEAD`, `git diff --name-only`, etc.
- `Bash(git diff*)` — would also match `git diff-index` (no space)

## Session Management

```bash
# Get session ID from JSON output
SESSION=$(claude -p "task" --output-format json | jq -r '.session_id')

# Resume a specific session
claude -p "follow up" --resume "$SESSION"

# Continue most recent session
claude -p "follow up" --continue
```

## System Prompt Customization

```bash
# Append to default system prompt
--append-system-prompt "Extra context here"
--append-system-prompt-file ./context.md

# Replace entire system prompt
--system-prompt "Custom instructions"

# MCP servers
--mcp-config '{"servers":{"name":{"command":"cmd","args":["arg"]}}}'
--mcp-config ./mcp-config.json
```

## Performance Tips

| Scenario | Recommended Flags |
|----------|-------------------|
| Quick scripted call | `--bare -p` |
| CI/CD pipeline | `--bare -p --allowedTools "Read,Bash"` |
| Long task | `-p` (no bare, let hooks/context load) |
| Structured extraction | `--output-format json --json-schema '{...}'` |

## Error Handling

```bash
RESULT=$(claude -p "task" --output-format json 2>&1)

# Check for errors
if echo "$RESULT" | jq -e '.is_error' > /dev/null 2>&1; then
  echo "Error: $(echo "$RESULT" | jq -r '.result')"
fi

# Timeout protection
timeout 300 claude -p "task" --output-format json
```

## Authentication

Priority order:
1. `ANTHROPIC_API_KEY` environment variable
2. `apiKeyHelper` in `--settings` JSON
3. Interactive login via `claude` (stored in keychain)

For Bedrock/Vertex:
```bash
export CLAUDE_CODE_USE_BEDROCK=1
export CLAUDE_CODE_USE_VERTEX=1
```
