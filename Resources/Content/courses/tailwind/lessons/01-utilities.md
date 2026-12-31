## One class, one job

Instead of writing a CSS rule for every component, Tailwind gives you small **utility classes** that each set one property: `p-4` is `padding: 1rem`, `text-lg` sets the font size, `bg-teal-600` the background. You compose them directly in HTML:

```html
<script src="dplib://tailwind.js"></script>
<div class="m-6 max-w-sm rounded-xl bg-white p-6 shadow-lg">
  <p class="text-sm font-semibold uppercase tracking-wide text-teal-600">New course</p>
  <h2 class="mt-1 text-2xl font-bold text-slate-900">Tailwind CSS Essentials</h2>
  <p class="mt-2 text-slate-600">Style anything without leaving your HTML.</p>
  <button class="mt-4 rounded-lg bg-teal-600 px-4 py-2 font-medium text-white">Start</button>
</div>
```

Press **Preview**: the bundled Tailwind browser build reads the classes and generates exactly the CSS they need.

## Scales instead of magic numbers

Values come from consistent **scales**, which keeps designs coherent:

| Area | Examples | Meaning |
|------|----------|---------|
| Spacing | `p-2`, `mt-4`, `gap-6`, `px-8` | multiples of 0.25rem (`4` = 1rem) |
| Color | `bg-sky-500`, `text-slate-700`, `border-rose-300` | palette name + shade 50–950 |
| Type | `text-sm` … `text-4xl`, `font-bold`, `leading-tight` | size, weight, line height |
| Size | `w-full`, `w-64`, `max-w-md`, `h-screen` | widths and heights |
| Borders | `border`, `border-2`, `rounded`, `rounded-full` | width and radius |

Side-specific spacing: `pt` (top), `pr`, `pb`, `pl`, `px` (left + right), `py` (top + bottom). Arbitrary values are possible when needed: `w-[37rem]`, `bg-[#ff6600]`.

> [!NOTE] Why utilities?
> You never invent class names, you never wonder whether a CSS rule is still used, and changing a component means editing one place: its markup. The trade-off is longer class lists — which components (lesson 4) help with.

```quiz id=tw-util-q1 type=single skill=tw-utilities
? Which classes give an element 1rem of horizontal padding and 0.5rem of vertical padding?
+ `px-4 py-2`
- `p-4 p-2`
- `px-2 py-4`
- `padding-x-4`
> `px` sets left and right, `py` top and bottom; 4 = 1rem, 2 = 0.5rem.
```

```quiz id=tw-util-q2 type=fill skill=tw-utilities
? Complete the class that makes text white: `text-____`
= white
> Colors without shades, such as white and black, are written as `text-white`, `bg-black`.
```

```exercise
tw-ex-badge
```

> [!SUMMARY]
> - Each utility sets one property; combine them in the `class` attribute.
> - Spacing, color and type follow scales (`p-4` = 1rem, `text-slate-700`).
> - Arbitrary values (`w-[37rem]`) exist for the rare exception.
