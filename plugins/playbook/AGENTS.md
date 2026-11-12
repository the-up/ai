# Up Solutions Playbook

The workflow rules apply to every task, in this order. The topic rules apply when the project's profile and the files you change call for them; the [Project Profile](skills/project-profile/SKILL.md) rules say which ones.

Each rule is also a skill in the `playbook` plugin, named after its folder (for example `playbook:core-rules` for `skills/core-rules/SKILL.md`). When the plugin is installed, load the rules as skills.

The plugin also has two builder subagents and two reviewer subagents, each named after the model it runs on: `playbook:builder-opus` and `playbook:builder-fable`, and `playbook:reviewer-opus` and `playbook:reviewer-fable`. A session takes every task and question as it arrives and writes none of the tasks' files itself: a builder builds each task's code and tests in the worktree it's given, and a reviewer reviews each change. The [Core Rules](skills/core-rules/SKILL.md) say how to work with them and which ones to choose.

## Workflow

1. [Core Rules](skills/core-rules/SKILL.md)
2. [Communication](skills/communication/SKILL.md)
3. [Project Profile](skills/project-profile/SKILL.md)
4. [Service Access](skills/service-access/SKILL.md)
5. [Task Management](skills/task-management/SKILL.md)
6. [Live Task Updates](skills/live-task-updates/SKILL.md)
7. [Worktrees and Branches](skills/worktrees-and-branches/SKILL.md)
8. [Discovery and Planning](skills/discovery-and-planning/SKILL.md)
9. The topic rules that fit the project's profile and the change
10. [Quality Checks](skills/quality-checks/SKILL.md)
11. [Commits](skills/commits/SKILL.md)
12. [Pull Requests](skills/pull-requests/SKILL.md)
13. [Task Completion](skills/task-completion/SKILL.md)

## Topics

- [Repository Structure](skills/repository-structure/SKILL.md)
- [Environment Variables](skills/environment-variables/SKILL.md)
- [Docker](skills/docker/SKILL.md)
- [Architecture and Code](skills/architecture-and-code/SKILL.md)
- [Rendering](skills/rendering/SKILL.md)
- [UI](skills/ui/SKILL.md)
- [State and Events](skills/state-and-events/SKILL.md)
- [Security](skills/security/SKILL.md), for every code change
- [Public Pages](skills/public-pages/SKILL.md)
- [Web Performance](skills/web-performance/SKILL.md)
- [Feature Flags](skills/feature-flags/SKILL.md), for every new feature or domain
- [Rewrites and Rollouts](skills/rewrites-and-rollouts/SKILL.md)
- [Testing](skills/testing/SKILL.md), for every change in behavior
- [Code Comments](skills/code-comments/SKILL.md), for every change to code or configuration

The [Artifacts](skills/artifacts/SKILL.md) rules apply in every session, with or without a task: load them when you write, publish, or update an artifact, a doc, or an HTML report.

The [Machine Setup](skills/machine-setup/SKILL.md) rules aren't part of the task workflow: load them when you set up a computer or when something they cover is missing.
