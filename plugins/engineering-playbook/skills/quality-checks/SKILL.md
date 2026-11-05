---
name: quality-checks
description: "Quality checks: finding and running the lint, format, type check, test and build commands, never silencing errors, lefthook for Git hooks, and wiring the checks to the pre-commit hook and CI. Load when running checks after a change and before a PR."
---

# Quality Checks

- Use the existing lint, format, and static analysis tools if they're suitable and maintained; if they're missing or inadequate, set them up.
- Determine the quality commands from the repository scripts and CI: lint, format, type check, test, build.
- Run the relevant checks after each step and all required checks before the PR.
- Fix the errors your change causes; report pre-existing and environment-related problems separately.
- Don't get around errors by silencing them, removing checks, or adding unnecessary exceptions; if a rule needs to change, say so explicitly.
- Use lefthook for Git hooks; don't install husky. If the repository uses another hook manager, follow it and propose moving to lefthook.
- Wire the fast checks (format, lint) to the pre-commit hook and all checks to CI.
