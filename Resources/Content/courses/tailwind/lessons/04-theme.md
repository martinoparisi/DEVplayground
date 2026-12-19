## Your own design tokens

Tailwind v4 is configured in CSS. Inside a `<style type="text/tailwindcss">` block (or your build's CSS file), the `@theme` directive defines **design tokens** as CSS variables, and Tailwind generates utilities for them automatically:

```html
<script src="dplib://tailwind.js"></script>
<style type="text/tailwindcss">
  @theme {
    --color-brand: #0f766e;
    --color-brand-light: #ccfbf1;
    --font-display: "Avenir Next", "Helvetica Neue", sans-serif;
    --radius-card: 1.25rem;
  }
</style>
<div class="m-6 max-w-sm rounded-card bg-brand-light p-6">
  <h2 class="font-display text-2xl font-bold text-brand">Brand colors</h2>
  <p class="mt-2 text-slate-700"><code>--color-brand</code> created <code>bg-brand</code>, <code>text-brand</code>, <code>border-brand</code>…</p>
  <button class="mt-4 rounded-lg border-2 border-brand px-4 py-2 font-semibold text-brand hover:bg-brand hover:text-white">Try it</button>
</div>
```

Naming follows a convention: `--color-*` creates color utilities, `--font-*` font families, `--radius-*` border radii, `--spacing` the spacing unit, `--breakpoint-*` new breakpoints.

## Avoiding repetition

Long class lists repeated on ten buttons are hard to maintain. There are two good fixes:

1. **Components** in your framework (a React `Button`, an Astro `<Button />`) — the class list lives in one place. This is the preferred approach.
2. **`@apply`** to bundle utilities into your own class when you only have HTML:

```html
<script src="dplib://tailwind.js"></script>
<style type="text/tailwindcss">
  @layer components {
    .btn { @apply rounded-lg px-4 py-2 font-medium transition; }
    .btn-primary { @apply btn bg-teal-600 text-white hover:bg-teal-700; }
    .btn-ghost { @apply btn text-teal-700 hover:bg-teal-50; }
  }
</style>
<div class="flex gap-3 p-6">
  <button class="btn-primary">Save</button>
  <button class="btn-ghost">Cancel</button>
</div>
```

> [!TIP] Production builds
> The browser build used here is perfect for learning and prototypes. Real projects install Tailwind with npm (via Vite, Next.js, Astro…), which scans your files at build time and ships only the CSS you use.

```quiz id=tw-theme-q1 type=single skill=tw-theme
? You add `--color-accent: #f59e0b;` inside `@theme`. Which class now exists?
+ `bg-accent`
- `bg-color-accent`
- `accent-bg`
- None: you also need a config file
> Theme variables in the `--color-*` namespace generate bg-, text-, border- utilities with the remaining name.
```

```quiz id=tw-theme-q2 type=truefalse skill=tw-theme
? With a component framework, extracting a reusable component is usually better than creating many @apply classes.
= true
> Components keep markup, behaviour and classes together; @apply is a fallback for plain HTML.
```

```exercise
tw-ex-theme
```

> [!SUMMARY]
> - `@theme` defines tokens (`--color-*`, `--font-*`, `--radius-*`) that become utilities.
> - Prefer components to repeat styles; `@apply` bundles utilities in plain CSS.
> - The browser build is for learning; production uses the build-time integration.
