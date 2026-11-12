# Up Solutions Playbook

Up Solutions' development rules and practices for AI coding agents, for the members of the Up Solutions organization. [AGENTS.md](AGENTS.md) lists the workflow rules in order and the topic rules that apply by each project's profile; each rule lives in `skills/<name>/SKILL.md`. The builder and reviewer subagents live in `agents/`.

The `playbook` plugin:

- provides each rule as a `playbook:<name>` skill,
- provides two builder subagents, each named after the model it runs on and each of which builds one task's code and tests for the session that orchestrates it: `playbook:builder-opus` for most tasks and `playbook:builder-fable` for the hardest ones,
- provides two reviewer subagents, named the same way, which review each task's change at the `xhigh` effort level and change no files: `playbook:reviewer-opus` for most changes and `playbook:reviewer-fable` for a change where a missed mistake is expensive,
- provides `scripts/watch-updates.sh`, which the Live Task Updates rule runs through the Monitor tool to watch GitHub, GitLab, Jira, Linear, or ClickUp for new updates,
- adds the `AGENTS.md` index to the context at the start of every session and after compaction.

## Sources

The topic rules draw on experience and on these sources:

- [Rebuilding the global town square from scratch](https://blog.x.com/en/engineering/rebuilding-the-global-town-square-from-scratch), X Engineering, 2026-11-04: rendering for each audience, web performance, gradual rollouts, and lint rules for code that AI agents write.
- [Feature Toggles (aka Feature Flags)](https://martinfowler.com/articles/feature-toggles.html), Pete Hodgson on martinfowler.com, 2017-10-09: flag types, where flag values live, toggle points, testing both states, and the carrying cost of flags.
- [11 principles for building and scaling feature flag systems](https://docs.getunleash.io/guides/feature-flag-best-practices), Unleash: runtime control, local evaluation, availability over consistency, unique names, and short-lived flags.
- [Flag evaluation](https://openfeature.dev/specification/sections/flag-evaluation), the OpenFeature specification: a vendor-neutral interface whose flag checks return the default instead of failing.
- [Reliable Product Launches at Scale](https://sre.google/sre-book/reliable-product-launches/), Site Reliability Engineering, Google: feature flag frameworks that roll out gradually and revert each change on its own.
- [Holistic Configuration Management at Facebook](https://sigops.org/s/conferences/sosp/2015/current/2015-Monterey/printable/008-tang.pdf), SOSP 2015: shipping code turned off and enabling it in stages with Gatekeeper.
- [How we ship code faster and safer with feature flags](https://github.blog/engineering/infrastructure/ship-code-faster-safer-feature-flags/), GitHub, 2021-04-27: staff shipping, percentage rollouts, CI runs with every flag off and on, and flag cleanup.
- [Piranha: Reducing Feature Flag Debt at Uber](https://2020.icse-conferences.org/details/icse-2020-Software-Engineering-in-Practice/16/Piranha-Reducing-Feature-Flag-Debt-at-Uber), ICSE SEIP 2020: removing stale flags.
- [Simplest possible feature toggle](https://www.thoughtworks.com/radar/techniques/simplest-possible-feature-toggle), Thoughtworks Technology Radar, 2020-05: a flag system no heavier than the project needs.
- [Google Cloud incident report](https://status.cloud.google.com/incidents/ow5i3PPK96RduMcb1SsW), 2025-06-12: a new code path without a flag or error handling, and a kill switch that took 40 minutes to roll out.
- [Cloudflare outage on November 18, 2025](https://blog.cloudflare.com/18-november-2025-outage/) and [on December 5, 2025](https://blog.cloudflare.com/5-december-2025-outage/), Cloudflare: validating generated configuration, global kill switches, and a kill switch path that had never been exercised.
- [`WKWebViewIOS.mm`](https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/API/ios/WKWebViewIOS.mm), [`WKContentViewInteraction.mm`](https://github.com/WebKit/WebKit/blob/main/Source/WebKit/UIProcess/ios/WKContentViewInteraction.mm), and [`UserInterfaceIdiom.mm`](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/PAL/pal/system/ios/UserInterfaceIdiom.mm), WebKit: the zoom to a focused form control, which aims for 16px text and runs only on the iPhone.
- [Meta viewport allows for zoom](https://www.w3.org/WAI/standards-guidelines/act/rules/b4f0c3/), W3C ACT rule: `user-scalable=no` and a `maximum-scale` under 2 fail WCAG 1.4.4.
- [16px or Larger Text Prevents iOS Form Zoom](https://css-tricks.com/16px-or-larger-text-prevents-ios-form-zoom/), CSS-Tricks, 2021-05-04: the zoom and the 16px threshold.

## Installation

In a Claude Code session, add the marketplace and install the plugin in one step:

```text
/plugin install playbook --marketplace the-up/up-solutions-plugins
```

For the other ways to install it, including through claude.ai, see the [marketplace README](../../README.md#installation).
