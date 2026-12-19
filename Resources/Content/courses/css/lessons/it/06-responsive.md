## Mobile first

Il design responsive adatta un layout allo schermo. L'approccio più solido è **mobile first**: scrivi gli stili di base per gli schermi piccoli (di solito una sola colonna), poi aggiungi **media query** che migliorano il layout quando lo spazio cresce.

```html
<style>
  .layout { display: grid; gap: 12px; }
  .layout > * { background: #ecfeff; padding: 12px; }
  @media (min-width: 640px) {
    .layout { grid-template-columns: 200px 1fr; }
  }
</style>
<div class="layout">
  <nav>Navigation</nav>
  <main>On narrow screens this sits below the navigation; from 640px it moves beside it.</main>
</div>
```

Passa tra Mobile, Tablet e Desktop nel playground Web per provare le query. Ricorda il meta tag viewport del corso di HTML: senza, i telefoni mostrano la pagina come una pagina desktop rimpicciolita e le media query non scattano mai.

> [!TIP] Breakpoint guidati dal contenuto
> Aggiungi un breakpoint dove il *tuo* layout inizia a sembrare sbagliato, non a larghezze di dispositivi specifici. I dispositivi cambiano ogni anno; il tuo contenuto no.

## Proprietà personalizzate

Le proprietà personalizzate (variabili CSS) memorizzano valori da riusare. Si definiscono con `--nome` e si leggono con `var(--nome)`, e si propagano in cascata e si ereditano come le altre proprietà:

```html
<style>
  :root { --accent: #0e8f7e; --radius: 10px; --space: 12px; }
  .card { border: 2px solid var(--accent); border-radius: var(--radius); padding: var(--space); }
  .card.warning { --accent: #d97706; }
  .card h3 { color: var(--accent); margin: 0 0 6px; }
</style>
<div class="card"><h3>Default</h3>Uses the theme accent.</div>
<div class="card warning" style="margin-top: 8px"><h3>Warning</h3>Overrides the variable locally.</div>
```

Ridefinire `--accent` su `.warning` cambia ogni punto che lo legge dentro quella scheda — perfetto per temi e modalità scura:

```css norun
@media (prefers-color-scheme: dark) {
  :root { --bg: #111827; --text: #e5e7eb; }
}
```

## Transizioni

Una **transizione** anima una proprietà quando il suo valore cambia, per esempio al passaggio del mouse:

```html
<style>
  .btn {
    background: #0e8f7e; color: white; border: 0; padding: 10px 18px; border-radius: 8px;
    transition: transform 150ms ease, background-color 150ms ease;
  }
  .btn:hover { transform: translateY(-2px); background: #0b7366; }
  @media (prefers-reduced-motion: reduce) {
    .btn { transition: none; }
  }
</style>
<button class="btn">Hover me</button>
```

Quando puoi, anima `transform` e `opacity`: costano poco al browser. Rispetta sempre `prefers-reduced-motion` — ad alcune persone il movimento provoca vertigini o nausea.

```quiz id=css-resp-q1 type=single skill=css-responsive
? In un foglio di stile mobile first, quale media query aggiunge un layout a due colonne per gli schermi più larghi?
+ `@media (min-width: 768px)`
- `@media (max-width: 768px)`
- `@media (orientation: portrait)`
> Mobile first significa stili di base per gli schermi piccoli, migliorati con query `min-width`.
```

```quiz id=css-resp-q2 type=single skill=css-responsive
? `.card { --gap: 4px }` e `:root { --gap: 16px }`. Quanto vale `var(--gap)` dentro una `.card`?
+ 4px
- 16px
> Le proprietà personalizzate si propagano e si ereditano; vince la definizione più vicina.
```

```quiz id=css-resp-q3 type=multiple skill=css-responsive
? Buone pratiche per il movimento? Seleziona tutte le risposte corrette.
+ Preferire l'animazione di `transform` e `opacity`
+ Disattivare o ridurre il movimento con `prefers-reduced-motion: reduce`
- Animare `width` e `top` per effetti fluidi
> Le proprietà di layout provocano costosi ricalcoli del layout; le trasformazioni no.
```

```exercise
css-ex-responsive
```

> [!SUMMARY]
> - Mobile first: stili di base per gli schermi piccoli, media query `min-width` per migliorare.
> - Il meta tag viewport è necessario perché le media query funzionino sui telefoni.
> - Le proprietà personalizzate (`--x`, `var(--x)`) si propagano in cascata — ottime per i temi.
> - Fai transizioni su `transform`/`opacity` e rispetta `prefers-reduced-motion`.
