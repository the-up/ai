---
name: ui
description: "UI rules: mobile-first responsive design, Tailwind CSS, shadcn/ui on Base UI, the icon library, theme tokens, and the bans on inline styles and CSS files. Load when changing UI, components, or styles."
---

# UI

- Build every interface mobile-first and responsive; serve images sized for the screen (`srcset` or the framework's image component).
- In projects where Tailwind applies, use the latest stable release of Tailwind CSS; report it if the browsers the project supports don't meet that release's requirements. In an existing project, propose installing or upgrading it as separate work.
- In React projects that use Tailwind, use shadcn/ui based on Base UI for UI components (`shadcn init -b base`) and add components with the shadcn CLI. If the project's shadcn setup uses Radix, continue with it. In non-React projects, ask the user which component library to use.
- Ask the user to choose the icon library among Lucide, Phosphor, and Tabler; if the project already uses one of them, continue with it without asking. Use icons as SVG components, not as an icon font, and set shadcn to the same library with `shadcn migrate icons`.
- Use theme tokens (shadcn CSS variables, `@theme`) for color, spacing, radius, and typography; don't write hard-coded values (`#1a1a1a`, `bg-[#1a1a1a]`).
- Don't write inline JS or CSS: don't use the `style` attribute, `<style>` and inline `<script>` blocks, or event attributes such as `onclick` in HTML. Exceptions: passing a runtime value through `style` only as a CSS variable that a Tailwind class uses (for example `bg-(--brand-color)`), JSON-LD data blocks, and framework-generated code.
- In Tailwind projects, don't create new CSS files, and don't use CSS modules, Sass/Less, CSS-in-JS, or component-scoped `<style>`. Only the entry CSS file that contains `@import "tailwindcss"` and the Tailwind and shadcn configuration files may exist; if a custom style is needed, define it in the entry file with `@theme`, `@utility`, or `@layer`.
- In the files you change, move CSS files, inline styles, and the use of other UI libraries to Tailwind and shadcn/ui; if Tailwind isn't installed or the migration would grow the task, propose the migration as separate work.
- Automate Tailwind class ordering with a formatter; enforce the inline style and CSS file bans with lint as far as the tools support it.
