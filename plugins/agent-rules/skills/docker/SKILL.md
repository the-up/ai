---
name: docker
description: "Docker and Docker Compose rules: the .docker/ layout, Compose project names, service naming, env_file, local port choice, conflicts between worktrees, pinned image versions, and removing resources after merge. Load when working with Dockerfiles, Compose, or containers."
---

# Docker

- Use Docker when it's needed, especially for local development services.
- Keep Docker files in this structure; if there's no prod Docker setup, create only the local files. Don't create a folder for a service that has no Dockerfile or configuration files of its own.

  ```text
  .docker/
    compose.local.yaml
    compose.prod.yaml
    <service>/
      local.Dockerfile
      prod.Dockerfile
      <service configuration files>
  ```

- Set the Compose project name explicitly with the top-level `name` (for example `<repo>-local`); otherwise the name is derived from the `.docker` folder and projects collide.
- In a task worktree, before starting Compose, write `COMPOSE_PROJECT_NAME=<worktree-folder>-local` in lowercase to `.docker/.env` (for example `<repo>-<task-key>-local`); Compose rejects uppercase names. Worktrees that use the same name count as the same Compose project: the second worktree recreates the first worktree's containers without a port error.
- Don't set `container_name`; name services after their function (for example `caddy`, `app`, `db`).
- Don't define application configuration and secrets with Compose `environment` or Dockerfile `ENV`/`ARG`; provide them from the existing `.env` with `env_file`. If a secret is needed at build time, use a BuildKit secret mount.
- Use `restart: "no"` for every service locally.
- Choose local host ports from the 10000–32767 range, using values that nothing on the machine listens on and that no other project in the root folder defines; unless it's needed, bind only to `127.0.0.1`. Leave container ports at their defaults.
- Start, stop, and remove only your own worktree's Compose project; don't stop or delete the containers, volumes, and networks of other worktrees and projects without approval.
- Worktrees of the same repository use the same host ports. If a port is taken, tell the user which project or process uses it; if the user approves, stop it (a Compose project with `docker compose -p <project> stop`), then start your own project.
- During post-merge cleanup, before removing the task worktree, remove the Compose project together with its containers, networks, volumes, and images with `docker compose down --volumes --rmi all --remove-orphans`; also delete the containers and volumes you started outside Compose for the task. The networks of projects that aren't removed fill Docker's address pool, and new Compose projects can't start.
- Keep `.env*`, `.git`, dependency, and build folders out of the build context with `.dockerignore`.
- Use base images with pinned versions, not `latest`; use the same version locally and in prod. In the prod image, use a multi-stage build and a non-root user.
- Define Compose commands in the project's script mechanism (for example `package.json`, `composer.json`, `Makefile`).
