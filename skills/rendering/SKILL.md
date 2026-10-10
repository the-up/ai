---
name: rendering
description: "Choosing SSR, SSG, ISR or CSR, the boundary between server and client code (server-only), and the environment variables exposed to the client. Load when building pages or components in a web framework."
---

# Rendering (SSR / CSR)

- Determine the project's rendering model (SSR, SSG, ISR, CSR); follow the framework's server and client boundaries and its recommended folder structure.
- Choose the model for each page by its SEO, performance, data freshness, and security needs; ship to the client only the code that needs interactivity.
- Keep server code (secrets, database access, authorization) in modules separate from client code; enforce this boundary with tools such as `server-only` or with lint rules.
- Put only values that may be public in the environment variables exposed to the client (for example `NEXT_PUBLIC_`, `VITE_`).
