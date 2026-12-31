## Layout a due dimensioni

**CSS Grid** divide un contenitore in colonne e righe e colloca gli elementi nelle celle. Definisci le tracce sul contenitore:

```html
<style>
  .grid {
    display: grid;
    grid-template-columns: 1fr 2fr 1fr;
    gap: 12px;
  }
  .grid > div { background: #fae8ff; padding: 16px; }
</style>
<div class="grid">
  <div>1fr</div><div>2fr</div><div>1fr</div>
  <div>auto-placed</div><div>into the</div><div>next row</div>
</div>
```

L'unità `fr` significa «una frazione dello spazio libero»: `1fr 2fr 1fr` lo divide 25% / 50% / 25%. Gli elementi riempiono le celle in ordine, creando righe quando servono.

## repeat, minmax e auto-fill

```css norun
grid-template-columns: repeat(4, 1fr);                        /* four equal columns */
grid-template-columns: 240px 1fr;                             /* fixed sidebar + fluid content */
grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); /* as many 200px+ columns as fit */
```

L'ultimo schema è una delle righe più utili del CSS: una griglia di schede responsive **senza media query**. Ridimensiona l'anteprima (o passa alla larghezza mobile nel playground Web) per vedere cambiare le colonne:

```html
<style>
  .cards { display: grid; grid-template-columns: repeat(auto-fill, minmax(140px, 1fr)); gap: 10px; }
  .cards article { border: 1px solid #cbd5e1; border-radius: 10px; padding: 12px; }
</style>
<section class="cards">
  <article>Python</article><article>SQL</article><article>Git</article>
  <article>CSS</article><article>HTML</article><article>JavaScript</article>
</section>
```

## Collocare gli elementi

Gli elementi possono occupare più tracce con `grid-column` / `grid-row`, usando i numeri delle linee (le linee partono da 1) oppure `span`:

```html
<style>
  .layout {
    display: grid;
    grid-template-columns: 180px 1fr;
    grid-template-rows: auto 1fr auto;
    min-height: 220px;
    gap: 8px;
  }
  .layout > * { background: #e2e8f0; padding: 10px; }
  .top, .bottom { grid-column: 1 / -1; }
</style>
<div class="layout">
  <header class="top">Header spans both columns (1 / -1)</header>
  <nav>Sidebar</nav>
  <main>Content</main>
  <footer class="bottom">Footer</footer>
</div>
```

`1 / -1` significa «dalla prima linea all'ultima» — larghezza piena indipendentemente dal numero di colonne.

## Aree con nome

Per i layout di pagina, `grid-template-areas` disegna il layout come testo:

```css norun
.page {
  display: grid;
  grid-template-columns: 200px 1fr;
  grid-template-areas:
    "header header"
    "nav    main"
    "footer footer";
}
header { grid-area: header; }
nav    { grid-area: nav; }
main   { grid-area: main; }
footer { grid-area: footer; }
```

```quiz id=css-grid-q1 type=single skill=css-grid
? In una griglia larga 600px con `grid-template-columns: 200px 1fr 1fr` e senza gap, quanto è larga l'ultima colonna?
+ 200px
- 300px
- 400px
> 600 − 200 = 400px di spazio libero, divisi in parti uguali tra due colonne `1fr`.
```

```quiz id=css-grid-q2 type=single skill=css-grid
? Che cosa fa `grid-column: 1 / -1`?
+ Fa occupare all'elemento dalla prima all'ultima linea di colonna
- Nasconde l'elemento
- Lo colloca solo nell'ultima colonna
> I numeri di linea negativi contano dalla fine; `-1` è l'ultima linea.
```

```quiz id=css-grid-q3 type=truefalse skill=css-grid
? `repeat(auto-fill, minmax(200px, 1fr))` crea una griglia responsive senza media query.
= true
> Il browser inserisce tante colonne larghe almeno 200px quante ne permette il contenitore.
```

```exercise
css-ex-grid-cards
```

> [!SUMMARY]
> - `display: grid` + `grid-template-columns` definisce le tracce; `fr` divide lo spazio libero.
> - `repeat(auto-fill, minmax(Xpx, 1fr))` dà griglie di schede responsive.
> - Colloca gli elementi con le linee di `grid-column` / `grid-row`, con `span` o con le aree con nome.
