# Up Solutions Playbook

Up Solutions' development rules and practices for AI coding agents, for the members of the Up Solutions organization. [AGENTS.md](AGENTS.md) lists the workflow rules in order and the topic rules that apply by each project's profile; each rule lives in `skills/<name>/SKILL.md`.

The `playbook` plugin:

- provides each rule as a `playbook:<name>` skill,
- provides `scripts/watch-updates.sh`, which the Live Task Updates rule runs through the Monitor tool to watch GitHub, GitLab, Jira, Linear, or ClickUp for new updates,
- adds the `AGENTS.md` index to the context at the start of every session and after compaction.

The plugin ships no subagents. One session, the pilot, does every task from start to finish: it plans the task, writes its code and its tests, runs the checks, opens the PR, merges it once the checks pass, and updates the task. It runs no agents in parallel, and a task's change has no review step, as the [Core Rules](skills/core-rules/SKILL.md) say.

## Models and effort levels

| Role | What it does | Model and effort |
| :- | :- | :- |
| Pilot | The session that does every task from start to finish: it plans the task, writes its code and its tests, runs git and the checks, opens and merges the PR, and updates the task | Fable at `high`; Opus at `xhigh` when the Fable limit runs out |
| Moderator | The session that watches live streams, such as mail, Jira, GitHub, Slack, or a tool's own live stream, and passes what arrives to the other open sessions | Sonnet at `high` |

You start both sessions yourself. The plugin can't set a session's model or effort level: choose them with `--model` and `--effort` when you start the session, or with `/model` and `/effort` in it. Claude Code's default effort level for these models is `medium`, so set the level yourself.

### Why these

The choices come from a comparison of Claude Fable 5.2, Opus 5.5, Sonnet 5.5, and Haiku 5.5 for each role, with the numbers as published on 2026-11-13:

- **Pilot on Fable at `high`:** the pilot plans each task and builds it. Cognition's FrontierCode 2.0 scores whether a maintainer would merge the change, and runs Claude models in Claude Code: Fable 5.2 scores 38.8% at `medium`, 46.2% at `high`, and 50.2% at `xhigh`. Fable 5.2 also leads Opus 5.5 on Scale's HLE-Diamond, 72.4% to 55.0%, and on its Remote Labor Index, 41.25% to 21.25%, and Anthropic's effort guide says to start it at `high`.
- **Opus at `xhigh` when the Fable limit runs out:** on FrontierCode 2.0, Opus 5.5 scores 36.3% at `high`, 44.7% at `xhigh`, and 47.3% at `max`, at $2.42, $5.18, and $12.82 for each rollout: `xhigh` comes within 1.5 points of Fable 5.2 at `high`, and `max` adds 2.6 points for more than twice the cost. On Anthropic's SWE-bench Pro subset, Opus 5.5 at `xhigh` solves 96.5% of the tasks and Fable 5.2 at `high` 96.3%.
- **Moderator on Sonnet at `high`:** Anthropic describes Sonnet 5.5 as the best combination of speed and intelligence. Its effort guide starts well-specified multistep tool use at `medium` and moves to `high` for harder or longer work; a moderator's session stays open all day and decides for each update who needs it, so it runs at `high`. No source measures this role directly.

### Sources for the models

The comparison is written up in two pages. They are Claude artifacts that are private to their owner and may not stay online, so the sources they draw on are listed here as well.

- [Claude Rol Sıralaması v1](https://claude.ai/artifact/9VANAVbw8hKJSpWibpTM8j), in Turkish: the ranking from Anthropic's own sources.
- [Claude Rol Sıralaması v2](https://claude.ai/artifact/Vqgb3syc6Gy4sAxhinHCDb), in Turkish: the ranking after adding Cognition's FrontierCode and Scale's leaderboards, and what changed.
- [Introducing Claude Fable 5.2 and Claude Mythos 5.2](https://www.anthropic.com/claude-fable-and-mythos-5-2), Anthropic, 2026-11-09: when to use Fable, its orchestrator and advisor roles, and its benchmark table.
- [Introducing Claude Opus 5.5](https://www.anthropic.com/claude-opus-5-5), Anthropic, 2026-09-22: coding, code review, delegation to subagents, and prompt injection results.
- [Introducing Claude Sonnet 5.5](https://www.anthropic.com/claude-sonnet-5-5), Anthropic, 2026-09-28: its place next to Opus 5.5, its default effort levels, and its results at each effort level.
- [Introducing Claude Haiku 5.5](https://www.anthropic.com/claude-haiku-5-5), Anthropic, 2026-10-07: high-volume and subagent work, speed, and price.
- [Models overview](https://platform.claude.com/docs/en/models/overview) and [Choosing the right model](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model), Claude Platform docs: which model to start with, and each model's price, latency, and default effort level.
- [Effort](https://platform.claude.com/docs/en/build-with-claude/effort), Claude Platform docs: the effort levels and the recommended level for each model.
- [Optimizing for cost and intelligence](https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence), Claude Platform docs: SWE-bench Pro, agentic coding, and defect-search results for each model and effort level, with their cost.
- [Model configuration](https://code.claude.com/docs/en/model-config), Claude Code docs: the default effort levels, and how a session's model and effort are set.
- [Push events into a running session with channels](https://code.claude.com/docs/en/channels) and [Message your other Claude Code sessions](https://code.claude.com/docs/en/cross-session-messaging), Claude Code docs: how events reach a session and how sessions message each other.
- [FrontierCode Leaderboard](https://cognition.com/frontiercode) and [FrontierCode 2.0](https://cognition.com/blog/frontier-code-2.0), Cognition, 2026-10-27, rescored on 2026-11-11: the score and the cost of each model at each effort level, and how effort changes thoroughness and scope.
- [Scale leaderboards](https://labs.scale.com/leaderboard), Scale: [SWE Atlas](https://labs.scale.com/leaderboard/swe-atlas?tab=overall), [SWE-Bench Pro V2](https://labs.scale.com/leaderboard/swe_bench_pro_public_v2?tab=full), [HLE-Diamond](https://labs.scale.com/leaderboard/hle-diamond), [Remote Labor Index](https://labs.scale.com/leaderboard/rli), [HiL-Bench](https://labs.scale.com/leaderboard/hil), [MCP Atlas](https://labs.scale.com/leaderboard/mcp_atlas), [MultiChallenge](https://labs.scale.com/leaderboard/multichallenge?tab=large), and [Fortress](https://labs.scale.com/leaderboard/fortress).

## Sessions, history, and memory

- Start a new session for each day or each piece of work, and give it a name. A new session starts with only the instructions in its context:

  ```bash
  claude -n <name> --model fable --effort high
  ```

- Resume a session by its name to continue its conversation:

  ```bash
  claude --resume <name>
  ```

  Resuming sends the whole conversation again. After a break longer than the prompt cache lifetime, one hour on a subscription within plan usage and five minutes otherwise, the first message reprocesses all of it as uncached input. Every later message carries it too until it's compacted, and compaction drops detail. So resume to finish work that stopped, not to start the day. When several sessions have the same name, the name opens the session picker instead of resuming one, so give each session its own name.

- The [Machine Setup](skills/machine-setup/SKILL.md) rules keep session transcripts on the computer for seven days; keeping them costs nothing, only resuming one does. `/resume` opens the session picker, where `/` searches and `Space` previews a session. For a question that the task, the PR, or the repository doesn't answer, ask an old session without opening it. That's a resume too: it sends that whole conversation once, so it costs what a resume costs:

  ```bash
  claude -p --resume <session-id> "<question>"
  ```

- What has to outlive that goes where every session and every computer can read it: the task's comments, the PR, and the repository's instructions, as the [Task Management](skills/task-management/SKILL.md) and [Repository Structure](skills/repository-structure/SKILL.md) rules describe.
- The Machine Setup rules keep auto memory off, because it lives on one computer, outside the repository and its history, and the first 200 lines or 25 KB of its `MEMORY.md` load into every session.
- To keep usage low, run `/clear` between unrelated pieces of work, which costs nothing; see what fills the context with `/context`; turn off the connectors and MCP servers a project doesn't use; and keep the repository's index short.

### Sources for sessions and memory

- [Memory](https://code.claude.com/docs/en/memory), Claude Code docs: how `CLAUDE.md`, `AGENTS.md`, rules, and imports load, the Project instructions setting, and what auto memory stores and loads.
- [Sessions](https://code.claude.com/docs/en/sessions), Claude Code docs: naming, resuming, and finding sessions, and asking a session a question without opening it.
- [Costs](https://code.claude.com/docs/en/costs), Claude Code docs: what uses tokens and how to keep usage low.
- [Prompt caching](https://code.claude.com/docs/en/prompt-caching), Claude Code docs: the cache lifetime, and what a resumed session costs after a break longer than it.
- [Context window](https://code.claude.com/docs/en/context-window), Claude Code docs: what fills the context, and what comes back after compaction.

## Sources

The topic rules draw on experience and on the sources that each rule lists at its end: [Artifacts](skills/artifacts/SKILL.md), [Feature Flags](skills/feature-flags/SKILL.md), [Local Environment](skills/local-environment/SKILL.md), [Public Pages](skills/public-pages/SKILL.md), [Rendering](skills/rendering/SKILL.md), [Rewrites and Rollouts](skills/rewrites-and-rollouts/SKILL.md), [UI](skills/ui/SKILL.md), and [Web Performance](skills/web-performance/SKILL.md).

## Installation

In a Claude Code session, add the marketplace and install the plugin in one step:

```text
/plugin install playbook --marketplace the-up/ai
```

For the other ways to install it, including through claude.ai, see the [marketplace README](../../../../README.md#installation).
