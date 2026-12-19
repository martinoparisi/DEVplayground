---
id: css-ex-grid-cards
title: Responsive card grid
kind: write
difficulty: intermediate
runtime: web
lesson: css-grid
skills: css-grid
---
## Description
Turn `.cards` into a grid that fits **as many columns as possible with each card at least 200px wide**, all columns equal, with a gap of at least 12px — and **no media queries**.

## Objective
Use `repeat(auto-fill, minmax())` for responsive grids.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Cards</title><link rel="stylesheet" href="style.css"></head>
<body>
  <section class="cards">
    <article>Python</article><article>JavaScript</article><article>SQL</article>
    <article>HTML</article><article>CSS</article><article>Git</article>
  </section>
</body>
</html>
```
```css file=style.css
.cards article {
  border: 1px solid #cbd5e1;
  border-radius: 10px;
  padding: 16px;
}
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Cards</title><link rel="stylesheet" href="style.css"></head>
<body>
  <section class="cards">
    <article>Python</article><article>JavaScript</article><article>SQL</article>
    <article>HTML</article><article>CSS</article><article>Git</article>
  </section>
</body>
</html>
```
```css file=style.css
.cards {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 16px;
}

.cards article {
  border: 1px solid #cbd5e1;
  border-radius: 10px;
  padding: 16px;
}
```

## Explanation
`auto-fill` creates as many tracks as fit; `minmax(200px, 1fr)` keeps each at least 200px and lets them share leftover space equally. The layout adapts to any width without breakpoints.

## Hints
1. Start with `display: grid` on `.cards`.
2. `grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));`
3. Add `gap: 16px;`.

## Tests
```test name="Grid container"
getComputedStyle(document.querySelector(".cards")).display === "grid"
```
```test name="Several equal columns at desktop width"
(() => { const cols = getComputedStyle(document.querySelector(".cards")).gridTemplateColumns.split(" ").map(parseFloat); return cols.length >= 3 && cols.every(c => c >= 200 && Math.abs(c - cols[0]) < 1); })()
```
```test name="Gap of at least 12px"
parseFloat(getComputedStyle(document.querySelector(".cards")).columnGap) >= 12
```

## Checks
- require `auto-(fill|fit)` Use repeat(auto-fill, …) or auto-fit.
- forbid `@media` Solve it without media queries.
