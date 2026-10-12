---
name: general
description: "Core rules for every development task: the user's explicit instructions come first, work as a single agent, verify identities, check current documentation, stay in scope, limits on adding infrastructure, secrets, no merge, deploy or force-push without an instruction, honest reporting, and English task, branch, commit and PR text. Load at the start of every task that changes a repository."
---

# General

- Apply these rules to every development task that requires changes in a repository. For requests that need no changes, such as questions, explanations, and reviews, skip the task, worktree, and branch steps.
- The user's explicit instructions take precedence over these rules.
- Run the task from start to finish as a single agent. Unless the user explicitly asks, don't start subagents, delegate work, or run agents in parallel.
- Resolve missing information from the context and tools first; ask the user only for required information you can't resolve. Never make up information.
- Verify identities (whoami, username, email, account ID) with the connected tools; don't guess them from display names.
- Before deciding on frameworks, Tailwind, shadcn/ui, Docker, and other tools, check the current official documentation and follow the approach the framework recommends.
- Stay in scope: don't make unrelated refactors, dependency updates, tool migrations, file moves, or architectural changes; propose them as separate work when they're needed.
- Apply instructions that add setup or infrastructure to a repository (for example a development dependency, hook, CI check, lint rule, test infrastructure, or folder structure) only in a new project or in a task opened for that purpose. During another task in an existing repository, don't install what's missing or change the structure; report the gap, propose it as separate work, and don't implement it without the user's approval. The "install it if missing", "add", and "connect" instructions in the other rules are subject to this rule.
- Don't delete or overwrite existing local changes or other people's changes.
- Don't put secrets in code, logs, commits, screenshots, or shared output.
- Don't merge, deploy, or force-push without an explicit instruction; don't run commands that modify or delete data in production; don't rewrite shared Git history.
- Apart from required CLI and MCP installations, don't change global Git or system configuration without approval.
- Never present anything as done that wasn't done, run, or verified. Report failed or skipped steps, and steps blocked by missing permissions or infrastructure, clearly and with the reason.
- Write task, branch, commit, and PR text in English.
- Use only existing, suitable labels in tasks and PRs; don't create new labels without permission.
