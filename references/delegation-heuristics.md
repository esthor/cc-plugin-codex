# When to Delegate to Claude Code

## Strengths Comparison

| Capability | Codex (gpt-5.3-codex / gpt-5.4) | Claude Code | Delegate? |
|-----------|---------------|-------------|-----------|
| Deep algorithmic reasoning | Stronger | Good | No — Codex |
| Mathematical proof | Stronger | Good | No — Codex |
| Architecture & system design | Good | Stronger | Yes → Claude |
| API/DX design | Good | Stronger | Yes → Claude |
| Code readability & naming | Good | Stronger | Yes → Claude |
| Documentation writing | Good | Stronger | Yes → Claude |
| Explaining code to humans | Good | Stronger | Yes → Claude |
| Long-context codebase understanding | Good | Stronger | Yes → Claude |
| Security audit (exhaustive) | Stronger | Good | No — Codex |
| Test case generation (exhaustive) | Stronger | Good | No — Codex |
| Creative problem-solving | Good | Stronger | Yes → Claude |
| Regex and pattern matching | Stronger | Good | No — Codex |
| Performance optimization | Stronger | Good | No — Codex |
| Commit/PR message writing | Good | Stronger | Yes → Claude |
| Code review (different perspective) | Strength A | Strength B | Yes → Claude (complementary) |

## Decision Framework

Ask these questions in order:

1. **Is this a bounded, well-defined subtask?** If not, break it down first.
2. **Does this play to Claude's unique strengths?** (architecture, naming, explanation, documentation, creative design) → Delegate
3. **Would a second perspective add value?** (code review, architecture review) → Delegate for review
4. **Is this something you've struggled with for 2+ attempts?** → Delegate for fresh eyes
5. **Does this require reading a lot of unfamiliar code?** → Delegate (Claude's long context helps)

If none of the above, do it yourself.

## Anti-Patterns

- Don't delegate simple edits (overhead isn't worth it)
- Don't delegate algorithmic optimization (that's your strength)
- Don't delegate if you can't verify the output (always review Claude's work)
- Don't run Claude without tool permissions (it needs Read/Edit/Bash to be useful)
- Don't ignore Claude's session IDs (they enable powerful follow-up workflows)
