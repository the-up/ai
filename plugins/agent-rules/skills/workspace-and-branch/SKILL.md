---
name: workspace-and-branch
description: "A separate clone for every task, the clone folder name, creating the task branch from the main branch, the branch name format and regex, and removing the clone after merge. Load before touching code, when creating a branch, and during post-merge cleanup."
---

# Workspace and Branch

- Develop every task in its own clone; don't share a folder with other sessions or agents.
- Determine the main branch from the remote repository. Clone into the session's root folder as `<repo>-<TASK-KEY>`, or as `<repo>-<slug>` when there's no task. For `<repo-url>`, use the `origin` URL of an existing clone if there is one:

  ```bash
  git clone --branch <main-branch> <repo-url> <repo>-<TASK-KEY>
  ```

- If the root folder is itself a repository, clone next to it, not inside it. If the folder for this task already exists, use it instead of cloning again.
- Create the task branch from the main branch in the clone; don't commit directly to the main branch or a protected branch.
- Name the branch `feature/<TASK-KEY>-<slug>`, or `feature/<slug>` when there's no task; the slug is short, lowercase kebab-case. The name must match this regex:

  ```text
  ^feature/([A-Z][A-Z0-9]+-[0-9]+-)?[a-z0-9]+(-[a-z0-9]+)*$
  ```

  Example: `feature/PROJ-123-prevent-duplicate-payments`

- As the last step of the post-merge cleanup, delete the task clone from the session's root folder. Before deleting it, confirm that the PR is merged and that the clone has no uncommitted changes, stashes, or unpushed commits; if anything remains, don't delete it, and ask the user.
