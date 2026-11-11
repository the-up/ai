---
name: task-completion
description: "Finishing a task: confirming that its review and checks left nothing to fix and that no stray files or changes remain; confirming the branch, test, lint, commit, PR, cleanup, task, worklog and status steps; and what to include in the final reply. Load before finishing the task and reporting to the user."
---

# Task Completion

- Confirm for each task that its change was reviewed as the [Core Rules](../core-rules/SKILL.md) describe and that neither the review nor the checks left anything to fix. Check with `git status` and `git diff --stat` against the base that only the files the task needs have changed, and leave no unnecessary files, debug output, comments, secrets, or out-of-scope changes.
- Confirm for each task that the applicable branch, test, lint, commit, PR, post-merge cleanup, task, worklog, and status steps are actually done.
- In the final reply, briefly report for each task the change, the verification results, the branch name, the PR and task links, the actual time logged, and any blockers.
