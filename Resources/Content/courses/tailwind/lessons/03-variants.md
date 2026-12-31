## Mobile-first breakpoints

Every utility can be prefixed with a **breakpoint**. Unprefixed classes apply to all screen sizes; `md:` applies from 48rem (768px) up, `lg:` from 64rem (1024px), and so on. You design for small screens first and add changes for larger ones:

```html
<script src="dplib://tailwind.js"></script>
<div class="grid grid-cols-1 gap-4 p-4 sm:grid-cols-2 lg:grid-cols-4">
  <div class="rounded-lg bg-sky-100 p-4">1</div>
  <div class="rounded-lg bg-sky-200 p-4">2</div>
  <div class="rounded-lg bg-sky-300 p-4">3</div>
  <div class="rounded-lg bg-sky-400 p-4">4</div>
</div>
<p class="p-4 text-sm md:text-lg">
  <span class="md:hidden">You are on a small screen.</span>
  <span class="hidden md:inline">You are on a medium or large screen.</span>
</p>
```

Use the **Web playground's** device buttons (desktop, tablet, phone) to watch the columns change.

## State variants

Prefixes also target states: `hover:`, `focus:`, `active:`, `disabled:`, `first:`, `odd:`… and they stack with breakpoints (`md:hover:bg-sky-700`).

```html
<script src="dplib://tailwind.js"></script>
<div class="space-y-3 p-6">
  <button class="rounded-lg bg-indigo-600 px-4 py-2 text-white transition hover:bg-indigo-700 active:scale-95 disabled:opacity-40" disabled>Disabled</button>
  <button class="rounded-lg bg-indigo-600 px-4 py-2 text-white transition hover:bg-indigo-700 active:scale-95">Hover me</button>
  <input class="block rounded-lg border border-slate-300 px-3 py-2 outline-none focus:border-indigo-500 focus:ring-2 focus:ring-indigo-200" placeholder="Focus me">
  <ul class="divide-y rounded-lg border">
    <li class="p-2 odd:bg-slate-50">Row one</li><li class="p-2 odd:bg-slate-50">Row two</li><li class="p-2 odd:bg-slate-50">Row three</li>
  </ul>
</div>
```

## Dark mode

`dark:` applies when the system uses a dark appearance (by default it follows the `prefers-color-scheme` media query):

```html
<script src="dplib://tailwind.js"></script>
<div class="m-4 rounded-xl bg-white p-6 text-slate-900 dark:bg-slate-800 dark:text-slate-100">
  This card follows your macOS appearance.
</div>
```

> [!MISTAKE] "sm:" does not mean "small screens only"
> `sm:text-xl` applies from the `sm` breakpoint **upwards**. To style only small screens, use the unprefixed class and override it at a larger breakpoint.

```quiz id=tw-var-q1 type=single skill=tw-variants
? An element has `class="text-sm lg:text-xl"`. What size is the text on a 900px-wide window?
+ `text-sm`, because lg starts at 1024px
- `text-xl`
- Both at once
> Breakpoints are minimum widths: lg (1024px) isn't reached at 900px.
```

```quiz id=tw-var-q2 type=truefalse skill=tw-variants
? Variants can be combined, for example `md:hover:underline`.
= true
> The style applies on hover, but only from the md breakpoint up.
```

```exercise
tw-ex-responsive-cards
```

> [!SUMMARY]
> - Mobile-first: unprefixed classes everywhere, `sm:`/`md:`/`lg:` from that width up.
> - State variants (`hover:`, `focus:`, `disabled:`, `odd:`) replace custom selectors.
> - `dark:` styles follow the system appearance.
