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

Install via the Codex plugin directory, or add to a local marketplace:

```jsonc
// User-level marketplace (~/.agents/plugins/marketplace.json)
{
  "name": "my-marketplace",
  "interface": {
    "displayName": "My Plugin Marketplace"
  },
  "plugins": {
    "cc-plugin-codex": {
      "source": {
        "type": "local",
        "path": "~/.agents/plugins/cc-plugin-codex"
      },
      "policy": {
        "installation": "allow",
        "authentication": "none"
      },
      "category": "developer-tools"
    }
  }
}

// Or repo-level marketplace ($REPO_ROOT/.agents/plugins/marketplace.json)
// Same format — scoped to the project
```

Then in Codex, run `/plugins` to install.

## Plugin Structure

```
.codex-plugin/
  plugin.json              # Plugin manifest
skills/
  claude-code/
    SKILL.md               # Main skill instructions
scripts/
  claude-run.sh            # General-purpose Claude Code invocation
  claude-review-loop.sh    # Iterative cross-review workflow
  claude-consensus.sh      # Independent architectural plan as JSON
references/
  claude-code-cli.md       # Claude Code CLI reference
  delegation-heuristics.md # When to delegate to Claude vs keep in Codex
```

## Requirements

- [Claude Code CLI](https://code.claude.com) installed and authenticated
- Anthropic API key or interactive login completed

## Why?

Codex and Claude have different strengths. Codex (gpt-5.3-codex / gpt-5.4) is exceptional at deep reasoning, mathematical precision, and exhaustive analysis. Claude excels at architecture, creative solutions, clear communication, and long-context understanding. This plugin lets you use both without switching tools.

## License

Apache 2.0
