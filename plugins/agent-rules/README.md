# Agent Rules

Development rules for AI coding agents. [AGENTS.md](AGENTS.md) lists the rules in workflow order, and each rule lives in `skills/<name>/SKILL.md`. The builder subagents live in `agents/`.

The `agent-rules` plugin:

- provides each rule as an `agent-rules:<name>` skill,
- provides two builder subagents, `agent-rules:builder` on Sonnet and `agent-rules:builder-opus` on Opus, each of which builds one task's code and tests for the session that launches it,
- provides `scripts/watch-updates.sh`, which the Live Updates rule runs through the Monitor tool to watch GitHub, GitLab, Jira, Linear, or ClickUp for new updates,
- adds the `AGENTS.md` index to the context at the start of every session and after compaction.

## Installation

In a Claude Code session, add the marketplace and install the plugin in one step:

```text
/plugin install agent-rules --marketplace https://github.com/hmtkyn/claude-plugins.git
```

For the other ways to install it, including through claude.ai, see the [marketplace README](../../README.md#installation).
