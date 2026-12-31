## Una classe, un compito

Invece di scrivere una regola CSS per ogni componente, Tailwind ti dà piccole **classi di utilità** che impostano ciascuna una proprietà: `p-4` è `padding: 1rem`, `text-lg` imposta la dimensione del testo, `bg-teal-600` lo sfondo. Le componi direttamente nell'HTML:

```html
<script src="dplib://tailwind.js"></script>
<div class="m-6 max-w-sm rounded-xl bg-white p-6 shadow-lg">
  <p class="text-sm font-semibold uppercase tracking-wide text-teal-600">New course</p>
  <h2 class="mt-1 text-2xl font-bold text-slate-900">Tailwind CSS Essentials</h2>
  <p class="mt-2 text-slate-600">Style anything without leaving your HTML.</p>
  <button class="mt-4 rounded-lg bg-teal-600 px-4 py-2 font-medium text-white">Start</button>
</div>
```

Premi **Anteprima**: la build per browser di Tailwind inclusa legge le classi e genera esattamente il CSS di cui hanno bisogno.

## Scale invece di numeri magici

I valori vengono da **scale** coerenti, il che mantiene armonico il design:

| Ambito | Esempi | Significato |
|------|----------|---------|
| Spaziatura | `p-2`, `mt-4`, `gap-6`, `px-8` | multipli di 0.25rem (`4` = 1rem) |
| Colore | `bg-sky-500`, `text-slate-700`, `border-rose-300` | nome della palette + tonalità 50–950 |
| Testo | `text-sm` … `text-4xl`, `font-bold`, `leading-tight` | dimensione, peso, interlinea |
| Dimensioni | `w-full`, `w-64`, `max-w-md`, `h-screen` | larghezze e altezze |
| Bordi | `border`, `border-2`, `rounded`, `rounded-full` | spessore e raggio |

Spaziatura per lato: `pt` (sopra), `pr`, `pb`, `pl`, `px` (sinistra + destra), `py` (sopra + sotto). Quando serve si possono usare valori arbitrari: `w-[37rem]`, `bg-[#ff6600]`.

> [!NOTE] Perché le utilità?
> Non inventi mai nomi di classi, non ti chiedi mai se una regola CSS sia ancora usata, e cambiare un componente significa modificare un solo posto: il suo markup. Il prezzo sono liste di classi più lunghe — che i componenti (lezione 4) aiutano a gestire.

```quiz id=tw-util-q1 type=single skill=tw-utilities
? Quali classi danno a un elemento 1rem di padding orizzontale e 0.5rem di padding verticale?
+ `px-4 py-2`
- `p-4 p-2`
- `px-2 py-4`
- `padding-x-4`
> `px` imposta sinistra e destra, `py` sopra e sotto; 4 = 1rem, 2 = 0.5rem.
```

```quiz id=tw-util-q2 type=fill skill=tw-utilities
? Completa la classe che rende il testo bianco: `text-____`
= white
> I colori senza tonalità, come il bianco e il nero, si scrivono `text-white`, `bg-black`.
```

```exercise
tw-ex-badge
```

> [!SUMMARY]
> - Ogni utilità imposta una proprietà; combinale nell'attributo `class`.
> - Spaziatura, colore e testo seguono delle scale (`p-4` = 1rem, `text-slate-700`).
> - I valori arbitrari (`w-[37rem]`) esistono per le rare eccezioni.
