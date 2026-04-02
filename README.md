# Claude Code Plugin for Codex

The inverse of [codex-plugin-cc](https://github.com/openai/codex-plugin-cc). Call Claude Code from inside Codex.

## What It Does

Gives Codex the ability to delegate tasks to Claude Code, get reviews, request architectural guidance, and run collaborative workflows — all without leaving Codex.

## Workflows

| Workflow | Description |
|----------|-------------|
| **Code Review** | Send your diff to Claude for review (standard or adversarial) |
| **Architectural Consultation** | Get Claude's design opinion before implementing |
| **Task Delegation** | Hand off subtasks that play to Claude's strengths |
| **Cross-Review Loop** | Iterative review cycle between both agents |
| **Consensus Planning** | Both agents plan independently, then reconcile |
| **Documentation Generation** | Claude reads the codebase and writes docs |
| **Codebase Explanation** | Get a guided tour of an unfamiliar project |
| **Commit/PR Messages** | Claude writes clear, narrative commit messages |
| **Parallel Work** | Both agents work on different parts simultaneously |
| **Auto-Escalation** | Codex recognizes when Claude would do better and delegates |

## Installation

```bash
# Copy to your Codex skills directory
cp -r claude-code ~/.codex/skills/

# Or for project-level
cp -r claude-code .codex/skills/
```

Restart Codex to activate.

## Requirements

- [Claude Code CLI](https://code.claude.com) installed and authenticated
- Anthropic API key or interactive login completed

## Helper Scripts

- `scripts/claude-run.sh` — General-purpose Claude Code invocation with mode flags
- `scripts/claude-review-loop.sh` — Iterative cross-review workflow
- `scripts/claude-consensus.sh` — Get Claude's independent architectural plan as structured JSON

## Why?

Codex and Claude have different strengths. Codex (o3) is exceptional at deep reasoning, mathematical precision, and exhaustive analysis. Claude excels at architecture, creative solutions, clear communication, and long-context understanding. This plugin lets you use both without switching tools.

## License

Apache 2.0
