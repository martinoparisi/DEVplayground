## Utilità per Flexbox

`flex` trasforma un elemento in un contenitore flex; i suoi figli si allineano in riga. Le utilità di allineamento corrispondono direttamente alle proprietà di Flexbox:

| Classe | CSS |
|-------|-----|
| `flex` / `flex-col` | `display: flex` / `flex-direction: column` |
| `items-center` | `align-items: center` |
| `justify-between` | `justify-content: space-between` |
| `gap-4` | `gap: 1rem` |
| `flex-1` | cresce per riempire lo spazio rimanente |
| `flex-wrap` | va a capo su nuove righe |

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

## Utilità per Grid

Per i layout a due dimensioni, `grid` con `grid-cols-N` crea N colonne uguali; `col-span-2` rende un elemento più largo:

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

## Centrare, il classico

Un riquadro centrato a tutto schermo sono tre classi sul genitore: `flex min-h-screen items-center justify-center` — oppure con grid, `grid min-h-screen place-items-center`.

```quiz id=tw-layout-q1 type=multiple skill=tw-layout
? Quali liste di classi centrano un figlio sia in orizzontale sia in verticale dentro un genitore alto?
+ `flex items-center justify-center h-64`
+ `grid place-items-center h-64`
- `flex justify-between h-64`
- `text-center h-64`
> Flexbox richiede l'allineamento su entrambi gli assi; il place-items di grid lo fa con una classe. `text-center` allinea solo il testo in linea.
```

```quiz id=tw-layout-q2 type=single skill=tw-layout
? In un contenitore `grid grid-cols-4`, come fai occupare a un elemento metà riga?
+ `col-span-2`
- `w-1/2`
- `grid-cols-2`
- `flex-1`
> Occupare 2 colonne su 4 è metà della larghezza, e lo spazio tra le colonne resta coerente.
```

```exercise
tw-ex-pricing
```

> [!SUMMARY]
> - `flex`, `items-*`, `justify-*` e `gap-*` coprono i layout a una dimensione.
> - `grid grid-cols-N` e `col-span-N` coprono quelli a due dimensioni.
> - Centrare: `flex items-center justify-center` oppure `grid place-items-center`.
