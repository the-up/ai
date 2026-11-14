---
name: project-profile
description: "The project's profile before any topic rule: its type (an e-commerce storefront, a SaaS product, a content site, an internal tool, an API, a mobile app, a library, and so on), its audiences, its public and signed-in surfaces, its constraints, its stack, and its feature flag system, read from the repository or confirmed with the user, and which topic rules apply to it. Load at the start of every task, before the topic rules."
---

# Project Profile

- Before you apply a topic rule, know the project's profile: what the project is for decides which rules apply and how. Read the profile from the repository's index (`AGENTS.md` or `CLAUDE.md`) and its README. When they don't state it, infer it from the code, the routes, and the configuration, and confirm it with the user in one multiple-choice question; then add it to the repository's index, in the layout that the [Repository Structure](../repository-structure/SKILL.md) rules describe, as part of the task's change, as the [Task Management](../task-management/SKILL.md) rules say, so that the next task doesn't ask again.
- The profile answers these questions:
  - **Type:** an e-commerce storefront, a SaaS product, a content or marketing site, an internal tool or back office, an API or backend service, a data pipeline, a mobile or desktop app, a library or CLI, or infrastructure code. When a repository holds several parts, such as a storefront, its admin, and its API, profile each part.
  - **Audiences:** anonymous visitors, signed-in customers, staff, search engine crawlers, link-preview bots, and other services.
  - **Surfaces:** which pages or endpoints are public and meant to be found through search or shared as links, and which sit behind a sign-in.
  - **Constraints:** personal or payment data and the regulations that come with it (for example KVKK, GDPR, or PCI DSS), the markets and languages, the devices and networks of the audience, and the expected traffic.
  - **Stack:** the languages, the frameworks, the rendering model, and where the project runs.
  - **Feature flags:** where the project's flag values live (configuration, the application's database, or a remote flag service), where its flag catalog is, and who switches flags in each stage. When the project has no flag system, recommend one as the [Feature Flags](../feature-flags/SKILL.md) rules describe.
- Apply the topic rules by the profile:
  - **Every project:** the Feature Flags rules for every new feature or domain, with the flag system that fits the profile.
  - **Public pages that need search traffic or link previews**, as on a storefront, a content or marketing site, or a SaaS product's marketing pages: the [Public Pages](../public-pages/SKILL.md) rules, server rendering for every audience, as the [Rendering](../rendering/SKILL.md) rules describe, and the [Web Performance](../web-performance/SKILL.md) rules.
  - **Screens behind a sign-in**, as in a SaaS app or an internal tool: `noindex`, no SEO work, the rendering the framework recommends for interactive screens, and the Web Performance rules for navigation and interaction.
  - **Internal tools and back offices**, such as a storefront's admin: the inset shell with light, dark, and system themes from the [UI](../ui/SKILL.md) rules, no consent banner unless they track people, and server-side authorization for every action, as the [Security](../security/SKILL.md) rules require.
  - **APIs and backend services:** the Security, [State and Events](../state-and-events/SKILL.md), and [Architecture and Code](../architecture-and-code/SKILL.md) rules; the [UI](../ui/SKILL.md), Rendering, and Public Pages rules don't apply.
  - **Mobile apps:** the UI rules where the platform allows them, and the account deletion, privacy, and support requirements in the Public Pages rules; no SEO work.
  - **Libraries and CLIs:** backward compatibility of the public interface; the UI, Rendering, and Public Pages rules don't apply.
- Skip a rule that doesn't fit the profile, and say so when the user might expect it, for example "No SEO work: this is an internal tool."
