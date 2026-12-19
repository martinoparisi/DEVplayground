## I tuoi design token

Tailwind v4 si configura in CSS. Dentro un blocco `<style type="text/tailwindcss">` (o nel file CSS della tua build), la direttiva `@theme` definisce dei **design token** come variabili CSS, e Tailwind genera automaticamente le utilità corrispondenti:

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

I nomi seguono una convenzione: `--color-*` crea utilità di colore, `--font-*` famiglie di font, `--radius-*` raggi dei bordi, `--spacing` l'unità di spaziatura, `--breakpoint-*` nuovi breakpoint.

## Evitare le ripetizioni

Lunghe liste di classi ripetute su dieci pulsanti sono difficili da mantenere. Ci sono due buone soluzioni:

1. **Componenti** nel tuo framework (un `Button` React, un `<Button />` Astro) — la lista di classi sta in un solo posto. È l'approccio preferito.
2. **`@apply`** per raggruppare utilità in una tua classe quando hai solo HTML:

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

> [!TIP] Build di produzione
> La build per browser usata qui è perfetta per imparare e per i prototipi. I progetti reali installano Tailwind con npm (tramite Vite, Next.js, Astro…), che analizza i tuoi file in fase di build e distribuisce solo il CSS che usi.

```quiz id=tw-theme-q1 type=single skill=tw-theme
? Aggiungi `--color-accent: #f59e0b;` dentro `@theme`. Quale classe esiste adesso?
+ `bg-accent`
- `bg-color-accent`
- `accent-bg`
- Nessuna: serve anche un file di configurazione
> Le variabili del tema nello spazio `--color-*` generano utilità bg-, text-, border- con il nome rimanente.
```

```quiz id=tw-theme-q2 type=truefalse skill=tw-theme
? Con un framework a componenti, estrarre un componente riutilizzabile di solito è meglio che creare molte classi @apply.
= true
> I componenti tengono insieme markup, comportamento e classi; @apply è un ripiego per l'HTML semplice.
```

```exercise
tw-ex-theme
```

> [!SUMMARY]
> - `@theme` definisce token (`--color-*`, `--font-*`, `--radius-*`) che diventano utilità.
> - Preferisci i componenti per ripetere gli stili; `@apply` raggruppa utilità nel CSS semplice.
> - La build per browser serve per imparare; in produzione si usa l'integrazione in fase di build.
