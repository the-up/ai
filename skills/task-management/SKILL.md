---
name: task-management
description: "Task management with the project management tool (Jira, Linear, and others) and the Git history: the questions to ask at the start, searching for similar tasks, opening and updating tasks, status changes, the completion comment, and worklogs. Load when starting a development task, opening a PR, and finishing the task."
---

# Task Management

- Use the project management tool and the Git history as the project's knowledge base: keep work, decisions, rationale, and the relationships between tasks traceable there.
- At the start of every task, before touching code, ask the user in a single message whichever of these hasn't been answered yet:
  1. Is there a project management tool (Jira, Linear, a custom tool)? If so, which project or board?
  2. Who made the request; is it someone other than whoami?
  3. Who should the task and the PR be assigned to?
  4. Who are the PR reviewers?
  5. Which account or session should be used for each service in the task (Git hosting, project management, 1Password, and so on)?
- If the task needs a new service along the way, ask for that account too; never assume an account.
- If there's a tool, ask for access and connect in the order of preference in the [Services](../services/SKILL.md) rules; if you can't connect, ask the user before continuing without a task.
- Read the whole task and its acceptance criteria.
- Before opening a task, search for similar tasks, including closed and completed ones:
  - If a matching task hasn't been started, don't open a new one; fill in what's missing and work from it.
  - If a matching task has been started or is assigned to someone else, ask the user.
  - If the work relates to a completed task, open a new task and link it to that one.
  - If nothing matches, open a new task.
- Don't use sub-tasks. Link tasks only when you're sure, with a suitable link type the tool offers (for example relates to, blocks, duplicates).
- Open a new task with these fields:
  - **title:** a short, clear sentence that describes the requested work.
  - **description:** the goal, the scope, and testable acceptance criteria.
  - **label:** a label that fits the type of work.
- Leave the reporter as whoami; if someone else made the request, mention them in the description.
- When updating an existing task, don't delete requirements or change the reporter.
- When you start work, record the start time and move the task to the in-development status.
- When the PR is open, add the PR link to the task and move the task to the review status. Opening a PR doesn't finish the work; use the done status only when the project's completion criteria are met. Read the status names from the tool.
- When you finish, add a separate comment without touching the description: the changes and important technical decisions, the checks you ran and their results, remaining issues, and screenshots if there are any.
- If the tool supports it, log only measured or user-confirmed time as a worklog; don't log estimates, and don't log the same time twice.
- If there's no project management tool, skip the task steps and use the Git history as the knowledge base.
