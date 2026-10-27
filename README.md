# Claude Code Plugins by hmtkyn

This repository is the `hmtkyn` Claude Code plugin marketplace. Each plugin lives in its own folder under `plugins/`, and [`marketplace.json`](.claude-plugin/marketplace.json) lists it by name. A plugin's ID is its name followed by the marketplace name, such as `agent-rules@hmtkyn`.

## Plugins

| Plugin | ID | Description |
| :- | :- | :- |
| [Agent Rules](plugins/agent-rules) | `agent-rules@hmtkyn` | Development rules for AI coding agents as skills, with the rule index added to every session and builder subagents that build ready tasks at the same time |

## Installation

### With a claude.ai account

1. On claude.ai, go to **Customize > Plugins > Add > Add marketplace** and add `hmtkyn/claude-plugins`. The repository is private, so connect your GitHub account and give the Claude GitHub App access to it.
2. Turn on **Sync automatically** for the marketplace.
3. Add the plugins you want.

Each plugin reaches Claude Code sessions on every device signed in with the same account as `<plugin>@synced`, such as `agent-rules@synced`. Claude Code syncs plugins in the background each time it starts; to use an update in a session that's already open, run `/reload-plugins`.

### On a single device

```bash
claude plugin marketplace add https://github.com/hmtkyn/claude-plugins.git
claude plugin install agent-rules@hmtkyn
```

Because the repository is private, Claude Code clones it with your Git credentials, such as the ones `gh auth setup-git` stores. To keep the plugins updated, go to `/plugin` > **Marketplaces** > `hmtkyn` and select **Enable auto-update**.

## Set up a new computer

1. Install Claude Code and sign in.
2. Install the 1Password app on macOS, Windows, or Linux, sign in to your accounts, and turn on the CLI integration and the SSH agent under **Settings > Developer**.
3. Get the plugins: through the claude.ai account, or on the device after `gh auth login` and `gh auth setup-git`, as [Installation](#installation) describes.
4. Ask Claude to set up the computer. The Agent Rules plugin's Machine Setup rule installs the CLIs, writes the Claude Code settings, builds the SSH config from the SSH Key items in 1Password, sets the Git identities, and clones the repositories you name.

## Versioning

The plugins deliberately have no `version` field: Claude Code uses the commit SHA as the version, so every commit on the default branch reaches users through automatic updates. That's why `claude plugin validate` warns that no version is specified, and why CI runs it without `--strict`.

## Add a plugin

1. Create `plugins/<name>/.claude-plugin/plugin.json` with the plugin's `name`, a `description`, and `hmtkyn` as the `author`. Add the plugin's components, such as `skills/` or `hooks/hooks.json`, and a `README.md` next to them.
2. Add an entry to [`marketplace.json`](.claude-plugin/marketplace.json) with the same `name` and the source `./plugins/<name>`.
3. Add the plugin to the [table](#plugins), then run the checks below.

## Checks

[CI](.github/workflows/ci.yml) runs on every pull request and every push to `main`:

- `claude plugin validate` validates the marketplace from the repository root, then each plugin from its own folder, which also checks the plugin's skills and hooks.
- [`check-plugins.sh`](.github/scripts/check-plugins.sh) checks that each folder under `plugins/` has a manifest with the folder's name and a marketplace entry with the source `./plugins/<name>`, and that every relative marketplace source exists. It checks that each skill's `name` matches its folder and that its `description` is a single line of at most 1,024 characters without `<` or `>`, which the claude.ai sync treats as XML tags. For a plugin with an `AGENTS.md`, it also checks that the file links every skill and stays within the 10,000-character limit for hook output. Finally, it checks that relative links resolve.
- gitleaks scans the Git history for secrets.

On pull requests, [`check-pull-request.sh`](.github/scripts/check-pull-request.sh) also checks the title, branch name, and commit headers against the [commit](plugins/agent-rules/skills/commits/SKILL.md) and [branch](plugins/agent-rules/skills/workspace-and-branch/SKILL.md) rules.

Run the first two checks locally before you push:

```bash
claude plugin validate .
for plugin in plugins/*/; do claude plugin validate "$plugin"; done
.github/scripts/check-plugins.sh
```
