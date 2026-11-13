# Up Solutions AI

This repository holds the AI plugins, skills, and tools of [Up Solutions](https://up-solutions.net/en) for every AI coding agent its members use. Each agent has its own folder under [`providers/`](providers): today it holds the Claude Code plugins, and the other agents will follow there.

| Provider | Folder | Status |
| :- | :- | :- |
| Claude Code | [`providers/claude`](providers/claude) | Available |
| Codex, Cursor, Gemini, and others | `providers/<name>` | Coming later |

## Claude Code

The repository is the `up-solutions` Claude Code plugin marketplace. Its plugins are for the members of the Up Solutions organization, `the-up` on GitHub. Each plugin lives in its own folder under `providers/claude/plugins/`, and [`marketplace.json`](.claude-plugin/marketplace.json) lists it by name. A plugin's ID is its name followed by the marketplace name, such as `playbook@up-solutions`.

### Plugins

| Plugin | ID | Description |
| :- | :- | :- |
| [Up Solutions Playbook](providers/claude/plugins/playbook) | `playbook@up-solutions` | Development rules and practices for AI coding agents as skills, applied by each project's profile, with the rule index added to every session and builder and reviewer subagents that build and review each task while the session orchestrates |

## Access

The repository is private to Up Solutions. The members of the [the-up](https://github.com/the-up) organization can read it, and a member's other GitHub accounts, such as a work account at another company, get read access as outside collaborators. The Claude GitHub App is installed on the organization for all of its repositories, so it can read this one.

## Installation

### With a claude.ai account

1. On claude.ai, go to **Customize > Plugins > Add > Add marketplace** and add `the-up/ai`. When the dialog asks, connect a GitHub account that can read the repository.
2. Turn on **Sync automatically** for the marketplace.
3. Add the plugins you need, such as the Up Solutions Playbook.

Do this once in every claude.ai account you use. Each plugin then reaches Claude Code on every device signed in with that account as `<plugin>@synced`, such as `playbook@synced`. Claude Code syncs plugins in the background each time it starts; to use an update in a session that's already open, run `/reload-plugins`.

### On a single device

```bash
claude plugin marketplace add the-up/ai
```

```bash
claude plugin install playbook@up-solutions
```

A marketplace belongs to the device, not to a claude.ai account, so its plugins load with every account you sign in with on that device. Claude Code clones the private repository with a GitHub account that can read it: over SSH with a key in your SSH agent, such as the 1Password SSH agent, or over HTTPS with the Git credentials that `gh auth setup-git` stores. To keep the plugins updated, go to `/plugin` > **Marketplaces** > `up-solutions` and select **Enable auto-update**.

When a plugin also arrives from the claude.ai account, Claude Code loads the device's copy and reports the synced copy as not loaded.

## Set up a new computer

1. Install Claude Code and sign in.
2. Install the 1Password app on macOS, Windows, or Linux, sign in to your accounts, and turn on the CLI integration and the SSH agent under **Settings > Developer**.
3. Get the plugins: through the claude.ai account, or on the device with an SSH key or Git credentials that can read the repository, as [Installation](#installation) describes.
4. Ask Claude to set up the computer. The Playbook's Machine Setup rule installs the CLIs, writes the Claude Code settings, builds the SSH config from the SSH Key items in 1Password, sets the Git identities, and clones the repositories you name.

## Versioning

The Claude Code plugins deliberately have no `version` field: Claude Code uses the commit SHA as the version, so every commit on the default branch reaches users through automatic updates. That's why `claude plugin validate` warns that no version is specified, and why CI runs it without `--strict`.

## Add a Claude Code plugin

1. Create `providers/claude/plugins/<name>/.claude-plugin/plugin.json` with the plugin's `name`, a `description`, and Up Solutions as the `author`. Add the plugin's components, such as `skills/` or `hooks/hooks.json`, and a `README.md` next to them.
2. Add an entry to [`marketplace.json`](.claude-plugin/marketplace.json) with the same `name` and the source `./providers/claude/plugins/<name>`.
3. Add the plugin to the [table](#plugins), then run the checks below.

## Checks

[CI](.github/workflows/ci.yml) runs on every pull request and every push to `main`:

- `claude plugin validate` validates the marketplace from the repository root, then each plugin from its own folder, which also checks the plugin's skills and hooks.
- [`check-plugins.sh`](.github/scripts/check-plugins.sh) checks that each folder under `providers/claude/plugins/` has a manifest with the folder's name and a marketplace entry with the source `./providers/claude/plugins/<name>`, and that every relative marketplace source exists. It checks that each skill's `name` matches its folder and that its `description` is a single line of at most 1,024 characters without `<` or `>`, which the claude.ai sync treats as XML tags. It checks that each subagent selects its `model` with an alias (`fable`, `opus`, `sonnet`, or `haiku`) or `inherit`, never a full model ID, so that the subagents move to each new model. It checks that each subagent's `name` matches its file and ends with its `model` and `effort`, as in `builder-opus-xhigh`, and that a builder runs only on `opus` at `xhigh` and a reviewer only on `opus` at `high`. For a plugin with an `AGENTS.md`, it also checks that the file links every skill and stays within the 10,000-character limit for hook output. It checks that each shell code block in the Markdown files holds one command, so that every step copies and runs on its own. Finally, it checks that relative links resolve.
- gitleaks scans the Git history for secrets.

On pull requests, [`check-pull-request.sh`](.github/scripts/check-pull-request.sh) also checks the title, branch name, and commit headers against the [commit](providers/claude/plugins/playbook/skills/commits/SKILL.md) and [branch](providers/claude/plugins/playbook/skills/worktrees-and-branches/SKILL.md) rules.

Run the first two checks locally before you push:

```bash
claude plugin validate .
```

```bash
for plugin in providers/claude/plugins/*/; do claude plugin validate "$plugin"; done
```

```bash
.github/scripts/check-plugins.sh
```

## Add another AI provider

1. Create `providers/<name>/` for the agent, such as `providers/codex` or `providers/cursor`, with a `README.md` that says how to install what it holds.
2. Put the agent's manifest where the agent looks for it, as `.claude-plugin/marketplace.json` does for Claude Code, and point it at the folder under `providers/<name>/`.
3. Add the provider to the [provider table](#up-solutions-ai) and to [`providers/README.md`](providers/README.md), and extend the checks to cover it.
