---
name: pull-requests-and-merge
description: "PR rules: title and description, assignees, reviewers and labels, screenshots, squash merge, post-merge branch, Docker and clone cleanup, and repository settings. Load when opening a PR, merging, or checking repository settings."
---

# PRs, Merging, and Repository Settings

- Keep each PR small and focused on one purpose.
- Write the PR title in the header format from the [Commits](../commits/SKILL.md) rules and validate it the same way; with squash merge, it becomes the commit header.
- Write a short, professional description: the summary, the rationale, the verification results (including incomplete checks and access limits), and the full task link; where relevant, screenshots and important risks. Don't add empty sections, unnecessary technical dumps, or unverified claims.
- Set the assignees and reviewers from the answers collected at the start of [Task Management](../task-management/SKILL.md); add labels that fit the change.
- For UI changes, take screenshots of the real result and add them to the PR.
- Always use squash merge. After merging, delete the remote branch if it wasn't deleted; locally, switch to the main branch, run `git fetch --prune`, and after confirming that the PR is merged, delete the local branch with `git branch -D` (`-d` doesn't work after a squash merge). Then remove the task's Docker resources according to the [Docker](../docker/SKILL.md) rules and its clone according to the [Workspace and Branch](../workspace-and-branch/SKILL.md) rules.
- Check these repository settings (GitHub, GitLab, Bitbucket), and get the user's approval before changing any that differ:
  - only squash merge is allowed,
  - the squash commit message is built from the PR title and description, even for single-commit PRs (GitHub's default uses the commit message for single-commit PRs),
  - branches are deleted automatically after merge,
  - direct pushes to the main branch are disabled,
  - the quality checks are required checks that block merging.
