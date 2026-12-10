---
name: environment-variables
description: "Environment variables and secrets: configuration per stage, 1Password Environments, generating .env with one 1Password CLI command, keeping 1Password's approval prompts few (what asks and when, no op in a loop or to find out what exists, the MCP server for names and for adding secrets, telling the user before a step that asks more than once), never committing .env, and validating variables against a schema at startup. Load when working with configuration, .env files, secrets, or 1Password."
---

# Environment Variables

- Don't hard-code configuration; read it from the environment per stage (local, staging, prod).
- If the project has no secret management, propose 1Password Environments; use a separate Environment for each stage (for example `<repo>-local`, `<repo>-staging`, `<repo>-prod`).
- Generate the local `.env` in every worktree from the `<repo>-local` Environment with one command of the 1Password CLI; don't use 1Password's `.env` mount feature. Pass the Environment's ID and the account, so that the command also works on a computer with several accounts:

  ```bash
  op environment secret list <environment-id> --account <account> --reveal --format=dotenv > .env
  ```

- The command needs 1Password CLI 2.43.0 or later, from the stable channel. Don't use `op environment read`: 1Password deprecated it and removes it on January 20, 2027, and the stable CLI doesn't have it.
- Write `.env` as UTF-8 without a BOM: run the command in a POSIX shell or Git Bash, because in Windows PowerShell 5.1, `>` adds a BOM.
- Don't commit `.env` files; confirm that they're in `.gitignore`.
- Validate the required variables against a schema when the application starts; if any are missing or invalid, don't start the application.
- Don't read, generate, or print staging and prod secret values; the user enters them in 1Password. Mark the secret values you add as `concealed`.

## 1Password approvals

- Every approval that 1Password asks for stops the user, who confirms it with a fingerprint, a face, or a password and can't see on the prompt which session asks or why. Keep the approvals few. When a step will ask more than once, tell the user before you start it how many times it asks and what for.
- 1Password asks at these moments:
  - **The CLI** asks for each account in each terminal session, and the approval ends after ten minutes without use. On Windows, 1Password ties the approval to the process that starts `op`, so from Git Bash every `op` command asks again, also inside one script or loop: in a trial, a loop of 20 `op` commands asked 20 times, and the sessions of one day caused 83 approvals.
  - **The MCP server** asks once when a session authenticates and once for each Environment the session works with, and 1Password remembers both until it locks. The server returns the names of secrets, never their values.
  - **The SSH agent**, by default, asks once for each key and application, and 1Password remembers it until it locks, so `git fetch`, `git push`, and `ssh` don't ask each time: in the same trial, 42 of them in two hours came with 3 approvals.
  - **An MCP server that starts through `op run`** asks each time it starts. A command that starts every server, such as `claude mcp list`, asks once for each of them, so don't run it as a routine check.
  - `op --version`, `op --help`, and `op account list` never ask.
- Run one `op` command for one job, and never run `op` in a loop, whether over variables, items, or Environments.
- Don't use `op` to find out what exists, for example with `op vault list`, `op item list`, or `op environment list`. Take the account and the Environment's ID from the repository's instructions. When they're missing, find the account with `op account list` and the Environment with the MCP server's `list_environments`, and record both in the repository's index, as the [Task Management](../task-management/SKILL.md) rules say, so that no later session has to look them up.
- Don't check the sign-in with `op whoami`, and don't run `op signin`: in a new shell, `op whoami` reports that no account is signed in although the desktop app integration works.
- Use the MCP server for everything except reading values, before the CLI, as the [Service Access](../service-access/SKILL.md) rules say: listing the Environments and the names of their secrets, creating an Environment, and adding or changing secrets. Add or change all the secrets of a job in one `append_secrets` call, never with one `op environment secret create` for each variable.
- For what the MCP server can't do, such as renaming or deleting a secret, use one `op` command for each change, and tell the user first how many approvals that takes.
- When the user doesn't approve within a minute, `op` fails with `authorization timeout`. Don't run the command again: tell the user what waits for the approval, and continue when they answer.

Sources: [1Password app integration security](https://www.1password.dev/cli/app-integration-security), [Programmatically access 1Password Environments](https://www.1password.dev/environments/programmatic-access), [1Password Environments MCP Server](https://www.1password.dev/environments/mcp-server), and [Authorize SSH requests with 1Password](https://www.1password.dev/ssh/agent/authorization), 1Password.
