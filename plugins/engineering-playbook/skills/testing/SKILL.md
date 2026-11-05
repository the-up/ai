---
name: testing
description: "Testing rules: TDD, regression tests, the existing test infrastructure, choosing the test level, edge and error cases, deterministic tests, browsers and screen widths. Load when writing tests or code that changes behavior."
---

# Testing

- Practice TDD: write a failing test first, then the least code that makes it pass, then refactor. When fixing a bug, the first test is a regression test that reproduces the bug.
- Use the existing unit and e2e test infrastructure; if there's none, or it isn't enough for the change, set it up.
- Choose the test level by the scope and risk of the change; don't repeat coverage across levels unnecessarily.
- Besides the normal flow, test edge cases, error scenarios, and the scenarios in the [Security](../security/SKILL.md) rules.
- Write deterministic tests; don't make them depend on time, execution order, or real external services.
- Test the UI in the browsers the project supports and at least at mobile, tablet, and desktop widths.
