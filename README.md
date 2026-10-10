# Agent Rules

Development rules for AI coding agents. [AGENTS.md](AGENTS.md) lists the rules in workflow order, and each rule lives in `skills/<name>/SKILL.md`.

The repository is also a Claude Code plugin marketplace. Its `agent-rules` plugin:

- provides each rule as an `agent-rules:<name>` skill,
- adds the `AGENTS.md` index to the context at the start of every session and after compaction.

## Installation

### With a claude.ai account

1. On claude.ai, go to **Customize > Plugins > Add > Add marketplace** and add this repository. For a private repository, connect your GitHub account and give the Claude GitHub App access to the repository.
2. Turn on **Sync automatically** for the marketplace.
3. Add the `agent-rules` plugin.

The plugin reaches Claude Code sessions on every device signed in with the same account as `agent-rules@synced`. Claude Code syncs it in the background each time it starts; to use an update in a session that's already open, run `/reload-plugins`.

### On a single device

```bash
claude plugin marketplace add <owner>/agent-rules
claude plugin install agent-rules@agent-rules
```

To keep the plugin updated, go to `/plugin` > **Marketplaces** > `agent-rules` and select **Enable auto-update**.

If you also load the rules another way, such as a link under `~/.claude/rules`, remove it after installing the plugin; otherwise the rules load twice.

## Versioning

`plugin.json` deliberately has no `version` field: every commit on the default branch is a new version and reaches users through automatic updates.
