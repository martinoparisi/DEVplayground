## Breakpoint mobile first

Ogni utilità può avere come prefisso un **breakpoint**. Le classi senza prefisso valgono per tutte le dimensioni dello schermo; `md:` vale da 48rem (768px) in su, `lg:` da 64rem (1024px), e così via. Progetti prima per gli schermi piccoli e aggiungi le modifiche per quelli più grandi:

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

Usa i pulsanti dei dispositivi del **playground Web** (desktop, tablet, telefono) per vedere cambiare le colonne.

## Varianti di stato

I prefissi indicano anche degli stati: `hover:`, `focus:`, `active:`, `disabled:`, `first:`, `odd:`… e si combinano con i breakpoint (`md:hover:bg-sky-700`).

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

## Modalità scura

`dark:` si applica quando il sistema usa l'aspetto scuro (per default segue la media query `prefers-color-scheme`):

```html
<script src="dplib://tailwind.js"></script>
<div class="m-4 rounded-xl bg-white p-6 text-slate-900 dark:bg-slate-800 dark:text-slate-100">
  This card follows your macOS appearance.
</div>
```

> [!MISTAKE] «sm:» non significa «solo schermi piccoli»
> `sm:text-xl` si applica dal breakpoint `sm` **in su**. Per dare stile solo agli schermi piccoli, usa la classe senza prefisso e sovrascrivila a un breakpoint più grande.

```quiz id=tw-var-q1 type=single skill=tw-variants
? Un elemento ha `class="text-sm lg:text-xl"`. Di che dimensione è il testo in una finestra larga 900px?
+ `text-sm`, perché lg inizia a 1024px
- `text-xl`
- Entrambe insieme
> I breakpoint sono larghezze minime: a 900px lg (1024px) non viene raggiunto.
```

```quiz id=tw-var-q2 type=truefalse skill=tw-variants
? Le varianti si possono combinare, per esempio `md:hover:underline`.
= true
> Lo stile si applica al passaggio del mouse, ma solo dal breakpoint md in su.
```

```exercise
tw-ex-responsive-cards
```

> [!SUMMARY]
> - Mobile first: classi senza prefisso ovunque, `sm:`/`md:`/`lg:` da quella larghezza in su.
> - Le varianti di stato (`hover:`, `focus:`, `disabled:`, `odd:`) sostituiscono i selettori personalizzati.
> - Gli stili `dark:` seguono l'aspetto del sistema.
