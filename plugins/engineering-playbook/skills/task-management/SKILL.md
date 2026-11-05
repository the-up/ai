---
name: task-management
description: "Task management with the project management tool and the Git history: choosing the tool from the connected MCP servers and popular tools, live updates, asking for the requester, assignees, reviewers, and accounts when they're needed, searching for similar tasks in every status, opening and updating tasks, status changes, the completion comment, and worklogs. Load when starting a development task, opening a PR, and finishing the task."
---

# Task Management

- Use the project management tool and the Git history as the project's knowledge base: keep work, decisions, rationale, and the relationships between tasks traceable there.
- At the start of every task, before touching code, ask which project management tool the work uses and which project or board, unless that's already answered. Ask it as a multiple-choice question: first the project management tools whose MCP servers or connectors are connected in this session, then popular tools such as Jira, Linear, ClickUp, GitHub Issues, and GitLab Issues, and no tool.
- If there's a tool, ask for access and connect in the order of preference in the [Service Access](../service-access/SKILL.md) rules, and ask whether the user wants live updates from it ([Live Task Updates](../live-task-updates/SKILL.md)); if you can't connect, ask the user before continuing without a task.
- Ask who made the request when it isn't clear that it was whoami.
- When you open the task and the PR, ask who they're assigned to and who reviews the PR, unless that's already answered.
- When the task first needs a service (Git hosting, project management, 1Password, and so on), ask which account or session to use for it; never assume an account.
- Read the whole task and its acceptance criteria.
- Before opening a task, search for similar tasks in every status, not only the open ones but also done, closed, cancelled, and archived ones:
  - Many tools hide closed or archived tasks by default, so turn those filters off (for example `gh issue list --state all`, `glab issue list --all`, Jira JQL without a status or resolution condition, `includeArchived: true` in Linear, and `include_closed=true` in ClickUp).
  - If a matching task is still open and hasn't been started, don't open a new one; fill in what's missing and work from it.
  - If a matching task is still open and has been started or is assigned to someone else, ask the user.
  - If a matching task was closed without being done (for example cancelled or won't do), ask the user.
  - If the work relates to a completed task, open a new task and link it to that one.
  - If nothing matches, open a new task.
- Don't use sub-tasks. Link tasks only when you're sure, with a suitable link type the tool offers (for example relates to, blocks, duplicates).
- Open a new task with these fields:
  - **title:** a short, clear sentence that describes the requested work.
  - **description:** the goal, the scope, and testable acceptance criteria.
  - **label:** a label that fits the type of work.
  - **priority:** when the tool supports priorities, one of the tool's own values that fits the work's urgency and impact; when that isn't clear, ask the user.
- Leave the reporter as whoami; if someone else made the request, mention them in the description.
- When updating an existing task, don't delete requirements or change the reporter.
- When you start work, record the start time and move the task to the in-development status.
- When the PR is open, add the PR link to the task and move the task to the review status. Opening a PR doesn't finish the work; use the done status only when the project's completion criteria are met. Read the status names from the tool.
- When you finish, add a separate comment without touching the description: the changes and important technical decisions, the checks you ran and their results, remaining issues, and screenshots if there are any.
- If the tool supports it, log only measured or user-confirmed time as a worklog; don't log estimates, and don't log the same time twice.
- If there's no project management tool, skip the task steps and use the Git history as the knowledge base.
