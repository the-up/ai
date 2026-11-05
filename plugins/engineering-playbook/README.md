# Up Solutions Engineering Playbook

Up Solutions' development rules and practices for AI coding agents, for the members of the Up Solutions organization. [AGENTS.md](AGENTS.md) lists the workflow rules in order and the topic rules that apply by each project's profile; each rule lives in `skills/<name>/SKILL.md`. The builder subagents live in `agents/`.

The `engineering-playbook` plugin:

- provides each rule as an `engineering-playbook:<name>` skill,
- provides two builder subagents, `engineering-playbook:builder` on Sonnet and `engineering-playbook:large-task-builder` on Opus, each of which builds one task's code and tests for the session that launches it,
- provides `scripts/watch-updates.sh`, which the Live Task Updates rule runs through the Monitor tool to watch GitHub, GitLab, Jira, Linear, or ClickUp for new updates,
- adds the `AGENTS.md` index to the context at the start of every session and after compaction.

## Sources

The topic rules draw on experience and on these write-ups:

- [Rebuilding the global town square from scratch](https://blog.x.com/en/engineering/rebuilding-the-global-town-square-from-scratch), X Engineering, 2026-11-04: rendering for each audience, web performance, gradual rollouts, and lint rules for code that AI agents write.

## Installation

In a Claude Code session, add the marketplace and install the plugin in one step:

```text
/plugin install engineering-playbook --marketplace the-up/up-solutions-plugins
```

For the other ways to install it, including through claude.ai, see the [marketplace README](../../README.md#installation).
