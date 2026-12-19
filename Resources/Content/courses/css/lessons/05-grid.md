## Two-dimensional layout

**CSS Grid** divides a container into columns and rows and places items into the cells. Define the tracks on the container:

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

The `fr` unit means "a fraction of the free space": `1fr 2fr 1fr` splits it 25% / 50% / 25%. Items fill cells in order, creating rows as needed.

## repeat, minmax and auto-fill

```css norun
grid-template-columns: repeat(4, 1fr);                        /* four equal columns */
grid-template-columns: 240px 1fr;                             /* fixed sidebar + fluid content */
grid-template-columns: repeat(auto-fill, minmax(200px, 1fr)); /* as many 200px+ columns as fit */
```

The last pattern is one of the most useful lines in CSS: a responsive card grid with **no media queries**. Resize the preview (or switch to the mobile width in the Web playground) to watch the columns change:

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

## Placing items

Items can span tracks with `grid-column` / `grid-row`, using line numbers (lines start at 1) or `span`:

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

`1 / -1` means "from the first line to the last line" — full width regardless of the number of columns.

## Named areas

For page layouts, `grid-template-areas` draws the layout in text:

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
? In a 600px-wide grid with `grid-template-columns: 200px 1fr 1fr` and no gap, how wide is the last column?
+ 200px
- 300px
- 400px
> 600 − 200 = 400px of free space, split equally between two `1fr` columns.
```

```quiz id=css-grid-q2 type=single skill=css-grid
? What does `grid-column: 1 / -1` do?
+ Makes the item span from the first to the last column line
- Hides the item
- Places it in the last column only
> Negative line numbers count from the end; `-1` is the final line.
```

```quiz id=css-grid-q3 type=truefalse skill=css-grid
? `repeat(auto-fill, minmax(200px, 1fr))` creates a responsive grid without media queries.
= true
> The browser fits as many 200px-or-wider columns as the container allows.
```

```exercise
css-ex-grid-cards
```

> [!SUMMARY]
> - `display: grid` + `grid-template-columns` defines tracks; `fr` shares free space.
> - `repeat(auto-fill, minmax(Xpx, 1fr))` gives responsive card grids.
> - Place items with `grid-column` / `grid-row` lines, `span`, or named areas.
