---
name: local-environment
description: "Local development environment of PHP projects: the order on each operating system, Laravel Herd then Lerd then Docker on Windows and Lerd then Docker on macOS and Linux, installing Herd and activating Herd Pro, the limits of Herd's Windows PHP, Herd Pro's services and their ports, setting a project up under Herd, moving a Windows computer from Lerd to Herd, installing Lerd, setting a project up with Lerd step by step without lerd setup --all, the committed .lerd.yaml, Lerd's services and the values it writes into .env, RustFS as the local stand-in for AWS S3, the MCP servers of Herd and Lerd, and Git worktrees under Herd and Lerd. Load when setting up or changing a project's local environment, its local services, or its setup instructions."
---

# Local Environment

- Choose the local environment of a PHP project, such as Laravel, Symfony, or WordPress, by the operating system of the computer:
  - **Windows:** [Laravel Herd](https://herd.laravel.com/windows) first, [Lerd](https://lerd.sh) second, and Docker last. Herd runs PHP, nginx, and Node.js as native Windows programs, so a project stays under `C:\` and a `php` call doesn't go through WSL, and Herd Pro adds the databases and the other services a project needs. Herd writes each site's `.test` domain into the hosts file, which doesn't depend on DNS. Lerd runs PHP in a container inside WSL2: in a trial, each `php` call from Windows took about 2.5 seconds, and when something on the computer intercepts DNS, such as a VPN or a DNS filter, Lerd's `.test` domains don't resolve in Windows browsers.
  - **macOS and Linux:** Lerd first and Docker second. Don't recommend Laravel Herd there; where a project's instructions set up Herd for macOS or Linux, propose replacing them with Lerd as separate work.
- A project may offer more than one way, in this order, with Docker Compose as the [Docker](../docker/SKILL.md) rules describe. Keep them in step when you change one: the same PHP, Node.js, database, and service versions as prod, and the same environment variable names.

## Laravel Herd on Windows

- When Herd isn't installed, install it with the user's approval from [its download page](https://herd.laravel.com/download/windows), which serves the latest release; the `winget` package `BeyondCode.Herd` can lag behind it, and in a trial it offered 1.30.0 while the download page served 2.4.0. Before you run the installer, check with `Get-AuthenticodeSignature` that Beyond Code GmbH signed it. The installer needs administrator rights, for the HerdHelper service that writes the hosts file. A silent install with `/S` skips Herd's first-run setup, which downloads PHP and Node.js, so open Herd afterwards and finish it.
- When the user has a Herd Pro license, activate it in Herd's settings under Herd Pro, with the license key and the email it's registered to, from the user's 1Password.
- Herd's PHP is a Windows build without `pcntl` and `posix`, so Laravel Horizon, `php artisan pail`, and Octane with Swoole don't run under it. Windows also doesn't tell file names apart by case, so a class name in the wrong case works locally and fails on a Linux server. When a change depends on one of these, or on parity with prod, run it under Lerd or Docker.
- Use Herd Pro's services instead of installing a database or a cache on the computer, with the versions that prod runs. Each service has its own port, so several versions run side by side, and the MariaDB services accept `root` without a password. Herd's [version matrix](https://herd.laravel.com/docs/windows/herd-pro-services/service-versions) doesn't hold every version, for example MariaDB 11.4: take the closest one and say so in the project's README. An agent creates a service without prompts:

  ```powershell
  herd services:create mariadb --name=mariadb-10-11 --port=3306 --service-version=10.11 -n
  ```

- Herd starts RustFS with its console on the service's port plus one, so a RustFS service on port 9000 takes port 9001, where Herd's own API listens, and every `herd` command then fails with `Herd Pro is required to use services.` or `Herd API: HTTP 403`. Create RustFS on another port, such as 9100, whose console takes 9101.
- Herd Pro's mail server catches the application's mail on port 2525 once it's turned on in Herd's settings under Mail; `herd mail:config` prints the `.env` values that send mail into it.
- Set a project up in the task's worktree, created as the [Worktrees and Branches](../worktrees-and-branches/SKILL.md) rules describe, not in the main clone. In the worktree, `herd link` serves it at `http://<folder>.test`, so that each task has its own address, and points `APP_URL` in its `.env` at that address; its `--isolate` option pins the PHP version that prod runs. `herd secure` serves the site over HTTPS, and `herd site:services` with a category and a service name points the matching `.env` values at that Herd service:

  ```powershell
  herd link --isolate=8.3
  ```

  ```powershell
  herd secure
  ```

  ```powershell
  herd site:services database mariadb-10-11
  ```

- Before you remove the worktree, run `herd unlink` in it, which stops serving it and drops its PHP version and its HTTPS. Herd's MCP server can link a site but can't unlink one:

  ```powershell
  herd unlink
  ```

- Herd ships an MCP server, `herd-mcp.phar` in `%USERPROFILE%\.config\herd\bin`. Use it before the CLI, as the [Service Access](../service-access/SKILL.md) rules say, and register it for Claude Code at user scope with the full path of the file:

  ```powershell
  claude mcp add herd -s user -- cmd /c php C:/Users/<user>/.config/herd/bin/herd-mcp.phar
  ```

- Don't use Herd's workspaces for a task, although Herd's MCP server tells agents to create one instead of a Git worktree. `herd workspace` and the server's `workspaces` tool create a copy in a folder that Herd chooses, on a branch named after the workspace, outside the Worktrees and Branches rules, and they start only from a site that Herd serves, so the main clone would have to be served too, with whatever its `.env` points at. Don't run `herd workspace:merge` either: it merges the branch into the base branch on the computer, around the PR and its squash merge, and with `--push` it pushes that branch.
- When a Windows computer moves from Lerd to Herd, export Lerd's databases with `lerd db:export` first, then stop Lerd, because both bind ports 80 and 443. Lerd stays installed, with its data:

  ```powershell
  lerd stop
  ```

  Lerd otherwise starts again inside WSL every time WSL starts, with its DNS, its dashboard, its watcher, and every service container, so turn that off:

  ```powershell
  lerd autostart disable
  ```

  Remove Lerd from Claude Code and the other assistants too, because its MCP server, its `lerd` skill, and its instructions tell every session that the projects run on Lerd. `lerd mcp:disable-global` removes what `lerd mcp:enable-global` wrote, in Windows and in WSL:

  ```powershell
  lerd mcp:disable-global
  ```

  Then turn off Lerd's tray app in Task Manager under Startup apps, and remove `%LOCALAPPDATA%\lerd\bin` from the user `PATH` by hand, because `lerd path:disable` doesn't change the Windows `PATH`.

## Lerd

- Lerd serves each project at `https://<site>.test` with its own PHP and Node.js versions, and runs the databases and services the project needs as rootless Podman containers, on Linux, on macOS, and on Windows through WSL2. On Windows, its installer sets up WSL2, an Ubuntu distro, Podman, and the Windows integration, so that the sites open in Windows browsers with a trusted certificate and `lerd`, `php`, and `composer` work from any Windows terminal. Lerd's documentation says that file access under `C:\` is many times slower than on the Linux disk, so tell the user when a project sits under `C:\`. In a trial on Windows, pages that took 7 to 18 seconds from a Docker bind mount took under half a second under Lerd.
- Lerd keeps the PHP version inside the range its definition of the framework allows, whatever `.lerd.yaml` pins: in a trial it served a Laravel 8 application on PHP 8.1 although the project pinned 8.3. Check the version with `lerd which` after linking, and when it differs from prod, say so in the project's README and name Docker as the way that matches prod.
- When Lerd isn't installed, install it with the user's approval as its installation page describes for the operating system. Lerd's nginx binds ports 80 and 443, so it can't start while Herd or another local stack listens on them: tell the user which process holds the ports. On macOS and Linux, propose removing Herd; on Windows, stop the environment that the project doesn't use.
- Set a project up with Lerd's own commands, each run in the project's folder. A person can use the wizards: `lerd link` registers the site, `lerd init` asks for the PHP and Node.js versions, the database, the services, and the workers and saves the answers to `.lerd.yaml`, and `lerd setup` offers the steps to run. An agent can't answer a wizard, so it writes `.lerd.yaml` and runs the steps one by one:

  ```bash
  lerd link
  ```

  ```bash
  lerd composer install
  ```

  ```bash
  lerd env
  ```

  ```bash
  lerd php artisan migrate
  ```

  ```bash
  lerd npm ci
  ```

  ```bash
  lerd npm run build
  ```

- Don't run `lerd setup --all`: besides these steps it runs `lerd mcp:inject`, which writes assistant files into the repository, and a database seed, which a project may not have.
- Commit `.lerd.yaml`, so that `lerd link` restores the same setup on every computer. List the site's address in it under `domains`, so that `lerd link` doesn't rewrite the file, and name a preset service by the name Lerd gives it once it's installed, such as `mariadb-10-11`. Put the command that installs the preset into the project's README, such as `lerd service preset mariadb --version 10.11`, because `lerd link` doesn't always install it from the file.
- `lerd env` creates `.env` from `.env.example`, generates the application key, and rewrites the address of the site and the connection values of the services it detects. It also changes values a project may want to keep, such as the default disk, which becomes `s3` when the project has S3 settings. Write a value that must differ into the personal override, then run `lerd env` again:

  ```bash
  lerd env:override FILESYSTEM_DISK=public
  ```

- Leave `.env`, the backup `.env.before_lerd`, and the personal `.env.lerd_override` out of Git. Lerd adds the last two to `.gitignore` on every computer, so commit those two lines once.
- Use Lerd's own services instead of installing a database or a cache on the computer: MySQL, PostgreSQL, Redis, Meilisearch, RustFS, and Mailpit are built in, and presets add others, such as MariaDB. Choose the versions that prod runs. `lerd env` writes each service's host, port, and credentials into `.env`, so don't write them by hand.
- Use RustFS as the local stand-in for AWS S3, under Herd, Lerd, and Docker alike. Under Herd, it's Herd Pro's `rustfs` service, on a port other than 9000 as described above. Under Lerd, it's the `rustfs` service, which creates a bucket for each site. Give that service an address that the application and the browser both reach, with `lerd service domain rustfs rustfs`, which serves it at `https://rustfs.test`: a signed link to a private file then opens in the browser. Lerd makes a site's bucket public, so locally a private file is readable without a signature. Under Docker, it's a `rustfs` service built from the pinned `rustfs/rustfs` image, as the Docker rules describe. Don't recommend SeaweedFS, MinIO, or LocalStack for it; where a project runs one of them, replace it with RustFS in a task opened for that.
- Lerd ships an MCP server that runs framework commands, starts services and workers, and reads logs. Use it before the CLI, as the Service Access rules say. Register it once for the user's assistants:

  ```bash
  lerd mcp:enable-global
  ```

  Don't run `lerd mcp:inject` in a repository unless the user asks: it writes configuration and instruction files for every assistant it supports into the repository and merges its own text into `AGENTS.md`.

- Lerd serves each Git worktree of a linked site at its own subdomain, `https://<branch>.<site>.test`, so a task's worktree needs no second setup of the site.

Sources: [Installation](https://herd.laravel.com/docs/windows/getting-started/installation), [Services](https://herd.laravel.com/docs/windows/herd-pro-services/services), [Version Matrix](https://herd.laravel.com/docs/windows/herd-pro-services/service-versions), [Command Line](https://herd.laravel.com/docs/windows/advanced-usage/command-line), [AI Integrations](https://herd.laravel.com/docs/windows/advanced-usage/ai-integrations), [Workspaces](https://herd.laravel.com/docs/windows/sites/workspaces), and [Common Issues](https://herd.laravel.com/docs/windows/troubleshooting/common-issues), Laravel Herd; [Installation](https://lerd.sh/getting-started/installation), [Lerd for Windows](https://lerd.sh/getting-started/windows), [Services](https://lerd.sh/usage/services), [AI Integration (MCP)](https://lerd.sh/features/mcp), and [Git Worktrees](https://lerd.sh/features/git-worktrees), Lerd; [Install and configure RustFS with Docker](https://docs.rustfs.com/installation/docker/), RustFS.
