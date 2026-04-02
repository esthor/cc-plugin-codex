#!/usr/bin/env bash
# claude-consensus.sh — Get Claude's independent architectural plan
#
# Usage: claude-consensus.sh "task description"
#
# Returns Claude's plan as JSON so Codex can compare with its own approach.

set -euo pipefail

TASK="${1:-}"

if [ -z "$TASK" ]; then
  echo "Usage: claude-consensus.sh 'task description'"
  exit 1
fi

if ! command -v claude &> /dev/null; then
  echo "ERROR: Claude Code CLI not found."
  exit 1
fi

claude -p "You are providing an INDEPENDENT architectural plan. Do NOT write code yet.

Task: $TASK

Read the codebase first, then provide your plan as structured JSON:

{
  \"architecture\": \"How you'd structure this, patterns you'd use\",
  \"key_decisions\": [
    {\"decision\": \"...\", \"recommendation\": \"...\", \"tradeoff\": \"...\"}
  ],
  \"file_plan\": [
    {\"file\": \"path\", \"action\": \"create|modify|delete\", \"description\": \"...\"}
  ],
  \"edge_cases\": [\"...\"],
  \"testing_strategy\": \"...\",
  \"risks\": [\"...\"],
  \"estimated_complexity\": \"low|medium|high\"
}" \
  --allowedTools "Read,Bash(find *),Bash(git *),Bash(ls *)" \
  --output-format json \
  --json-schema '{
    "type": "object",
    "properties": {
      "architecture": {"type": "string"},
      "key_decisions": {"type": "array", "items": {"type": "object", "properties": {"decision": {"type": "string"}, "recommendation": {"type": "string"}, "tradeoff": {"type": "string"}}}},
      "file_plan": {"type": "array", "items": {"type": "object", "properties": {"file": {"type": "string"}, "action": {"type": "string"}, "description": {"type": "string"}}}},
      "edge_cases": {"type": "array", "items": {"type": "string"}},
      "testing_strategy": {"type": "string"},
      "risks": {"type": "array", "items": {"type": "string"}},
      "estimated_complexity": {"type": "string"}
    },
    "required": ["architecture", "key_decisions", "file_plan", "edge_cases", "testing_strategy", "risks"]
  }' \
  2>&1
