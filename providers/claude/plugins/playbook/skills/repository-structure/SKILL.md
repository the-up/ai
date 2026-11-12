---
name: repository-structure
description: "Repository folder and file layout: dot-prefixed folders for project material outside the application architecture (.docs/, .docker/) the Markdown files allowed at the root, and one command per code block in Markdown so each step copies and runs on its own. Load when adding a folder, a Markdown file, or commands to a Markdown file."
---

# Repository Structure

- Start folders that relate to the project but aren't part of the application architecture with a dot (for example `.docs/`, `.docker/`).
- Keep only standard Markdown files at the root: `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `AGENTS.md`, `CLAUDE.md`. Put other Markdown files under `.docs/`.
- In every Markdown file, such as a README, an `AGENTS.md`, or a skill, put each command the reader runs in its own fenced code block tagged with its shell (`bash`, `powershell`), one block per step, so that copying a block copies one command and pasting it runs. Don't stack several commands in one block: copied together, they reach the terminal as one line and fail. A single command that spans lines, such as a heredoc or a `\` continuation, stays in one block.
