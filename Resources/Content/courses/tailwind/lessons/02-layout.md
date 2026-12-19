## Flexbox utilities

`flex` turns an element into a flex container; its children line up in a row. Alignment utilities map directly to Flexbox properties:

| Class | CSS |
|-------|-----|
| `flex` / `flex-col` | `display: flex` / `flex-direction: column` |
| `items-center` | `align-items: center` |
| `justify-between` | `justify-content: space-between` |
| `gap-4` | `gap: 1rem` |
| `flex-1` | grow to fill the remaining space |
| `flex-wrap` | wrap onto new lines |

```html
<script src="dplib://tailwind.js"></script>
<nav class="flex items-center justify-between bg-slate-900 px-6 py-3 text-white">
  <span class="text-lg font-bold">DevShop</span>
  <ul class="flex gap-6 text-sm">
    <li>Products</li><li>Blog</li><li>About</li>
  </ul>
  <button class="rounded bg-white px-3 py-1 text-sm font-medium text-slate-900">Sign in</button>
</nav>
<div class="flex gap-4 p-6">
  <aside class="w-48 rounded-lg bg-slate-100 p-4">Sidebar</aside>
  <main class="flex-1 rounded-lg bg-white p-4 shadow">Main content grows to fill the row</main>
</div>
```

## Grid utilities

For two-dimensional layouts, `grid` with `grid-cols-N` creates N equal columns; `col-span-2` makes an item wider:

```html
<script src="dplib://tailwind.js"></script>
<section class="grid grid-cols-3 gap-4 p-6">
  <div class="col-span-3 rounded-lg bg-teal-600 p-4 text-white">Header spans all three columns</div>
  <div class="rounded-lg bg-slate-200 p-4">One</div>
  <div class="rounded-lg bg-slate-200 p-4">Two</div>
  <div class="rounded-lg bg-slate-200 p-4">Three</div>
  <div class="col-span-2 rounded-lg bg-slate-300 p-4">Wide</div>
  <div class="rounded-lg bg-slate-300 p-4">Narrow</div>
</section>
```

## Centering, the classic

A full-screen centered box is three classes on the parent: `flex min-h-screen items-center justify-center` — or with grid, `grid min-h-screen place-items-center`.

```quiz id=tw-layout-q1 type=multiple skill=tw-layout
? Which class lists center a child both horizontally and vertically inside a tall parent?
+ `flex items-center justify-center h-64`
+ `grid place-items-center h-64`
- `flex justify-between h-64`
- `text-center h-64`
> Flexbox needs both axes aligned; grid's place-items does it in one class. `text-center` only aligns inline text.
```

```quiz id=tw-layout-q2 type=single skill=tw-layout
? In a `grid grid-cols-4` container, how do you make an item take half the row?
+ `col-span-2`
- `w-1/2`
- `grid-cols-2`
- `flex-1`
> Spanning 2 of 4 columns is half the width, and the gap stays consistent.
```

```exercise
tw-ex-pricing
```

> [!SUMMARY]
> - `flex`, `items-*`, `justify-*` and `gap-*` cover one-dimensional layouts.
> - `grid grid-cols-N` and `col-span-N` cover two-dimensional ones.
> - Centering: `flex items-center justify-center` or `grid place-items-center`.
