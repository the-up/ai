---
name: service-access
description: "Order of preference for reaching third-party services (Git hosting, project management, 1Password, cloud providers): MCP, then CLI, then browser, and where the rules are that keep 1Password's approval prompts few. Load before connecting to a service or installing its MCP server or CLI."
---

# Service Access

- Reach third-party services (Git hosting, project management, 1Password, cloud providers, and so on) in this order of preference: **MCP > CLI > browser**.
  - If the service has an official MCP server, install it, tell the user, and use it. Don't install an unofficial MCP server without approval.
  - If there's no MCP server, use the service's official CLI; if it isn't installed, install it from the official source.
  - If neither exists, use the browser.
- 1Password asks the user to approve what its CLI, its MCP server, and its SSH agent do. Before you use one of them, read the approval rules in the [Environment Variables](../environment-variables/SKILL.md) rules, which keep those prompts few.
