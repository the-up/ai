---
name: core-rules
description: "Core rules for every development task: the user's explicit instructions come first, ask the user when these rules conflict with a repository's instructions, build ready tasks at the same time with builder subagents and merge their PRs in turn, verify identities, check current documentation, apply the topic rules by the project's profile and propose the practices that would change the architecture, stay in scope, limits on adding infrastructure, secrets, no merge, deploy or force-push without an instruction, honest reporting, English names, tasks, commits and PRs or MRs written in English in the user's voice without Claude session or artifact links or attribution, and renaming without leaving the old name behind. Load at the start of every task that changes a repository."
---

# Core Rules

- Apply these rules to every development task that requires changes in a repository. For requests that need no changes, such as questions, explanations, and reviews, skip the task, worktree, and branch steps.
- The user's explicit instructions take precedence over these rules.
- When these rules conflict with a repository's own instructions (its `CLAUDE.md`, `AGENTS.md`, rules, or skills), don't choose between them yourself: show the user both and ask which one to follow.
- Run each task from start to finish yourself. When two or more independent tasks are ready, build them at the same time, each by a builder subagent: `engineering-playbook:builder` for a well-scoped task, `engineering-playbook:large-task-builder` for a large, cross-system, or judgment-heavy one. Give each builder its task, the acceptance criteria, and the path of the task's own worktree, prepared as the [Worktrees and Branches](../worktrees-and-branches/SKILL.md) rules describe. Build tasks that change the same files one after another, not at the same time.
- Builders write code and tests only. Review each builder's work, and run git, the checks, the PRs, and the merges yourself. Open each task's PR when its work is ready; keep the PRs that wait their turn as drafts, and mark the next one ready when the one before it has merged. Where you have the instruction to merge, merge them in that order once their checks are green.
- Apart from builders, start subagents, delegate work, or run agents in parallel only when the user explicitly asks.
- Resolve missing information from the context and tools first; ask the user only for required information you can't resolve. Never make up information.
- Verify identities (whoami, username, email, account ID) with the connected tools; don't guess them from display names.
- Before deciding on frameworks, Tailwind, shadcn/ui, Docker, and other tools, check the current official documentation and follow the approach the framework recommends.
- Apply the topic rules that fit the project's profile, as the [Project Profile](../project-profile/SKILL.md) rules describe. The topic rules collect good practice from experience and from engineering write-ups: apply a practice within the task's scope, and when it would change the architecture, the infrastructure, or the stack, propose it to the user as separate work instead.
- Stay in scope: don't make unrelated refactors, dependency updates, tool migrations, file moves, or architectural changes; propose them as separate work when they're needed.
- Apply instructions that add setup or infrastructure to a repository (for example a development dependency, hook, CI check, lint rule, test infrastructure, or folder structure) only in a new project or in a task opened for that purpose. During another task in an existing repository, don't install what's missing or change the structure; report the gap, propose it as separate work, and don't implement it without the user's approval. The "install it if missing", "add", and "connect" instructions in the other rules are subject to this rule.
- Don't delete or overwrite existing local changes or other people's changes.
- Don't put secrets in code, logs, commits, screenshots, or shared output.
- Don't merge, deploy, or force-push without an explicit instruction; don't run commands that modify or delete data in production; don't rewrite shared Git history.
- Apart from required CLI and MCP installations, don't change global Git or system configuration without approval.
- Never present anything as done that wasn't done, run, or verified. Report failed or skipped steps, and steps blocked by missing permissions or infrastructure, clearly and with the reason.
- Name everything on the software side in English: code, files, folders, branches, labels, and the items you create in tools such as 1Password.
- Write tasks and their comments, commits, and PRs or MRs in English and in the user's voice, as the user would write them. Don't put a link to a Claude session or a Claude artifact in them, and don't add Claude attribution such as a `Co-Authored-By` trailer or a "Generated with Claude Code" line.
- After you rename a repository, package, plugin, or anything else, use only the new name in every description, README, manifest, label, PR, and commit message, without "formerly" notes, and register or install it again under the new name instead of relying on a redirect.
- Use only existing, suitable labels in tasks and PRs; don't create new labels without permission.
