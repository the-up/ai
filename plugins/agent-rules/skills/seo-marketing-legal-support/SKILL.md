---
name: seo-marketing-legal-support
description: "For public pages: SEO (meta tags, canonical URL, Open Graph, JSON-LD, robots.txt, sitemap, hreflang), noindex for staging and preview, consent for cookies and tracking, legal pages, account deletion, a support channel, WCAG 2.2 AA, and Core Web Vitals. Load when building public pages, tracking, or consent flows."
---

# SEO, Marketing, Legal, and Support

- If the project has public pages, cover: a unique `title` and meta description, a canonical URL, Open Graph and X (Twitter) card tags, structured data (JSON-LD), `robots.txt`, `sitemap.xml`, and `hreflang` if the site is multilingual.
- Render these tags and the main content on the server; keep them accessible without JavaScript.
- Make staging and preview environments `noindex`.
- Don't run non-essential cookies, scripts, or client-side or server-side tracking events without the user's consent. Rejecting must be as easy as accepting; save the choice and let the user change it later. Use Consent Mode for Google tags and App Tracking Transparency for tracking on iOS.
- Make the required legal pages accessible (privacy policy, KVKK privacy notice, cookie policy, terms of use, and the terms of sale and returns for e-commerce). Don't write legal text yourself; ask the user for the approved text.
- In products where users create accounts, provide a way to delete the account and its data (required by KVKK/GDPR, the App Store, and Google Play).
- In user-facing products, provide a support channel (contact, help page); on error screens, show a request ID that the support team can find in the logs.
- Target WCAG 2.2 AA for accessibility and Core Web Vitals for performance.
- Add meta, Open Graph, cookie consent, and accessibility checks to the e2e tests; verify that no tracking request is sent before consent is given.
