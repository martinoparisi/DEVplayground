---
id: css-ex-responsive
title: Mobile-first layout with a theme variable
kind: write
difficulty: intermediate
runtime: web
lesson: css-responsive
skills: css-responsive, css-grid
---
## Description
Edit the `<style>` in `index.html` so that:

- `.layout` is a **single column** on narrow screens and becomes **two columns** (sidebar + content) at **700px and wider**, written mobile first with a `min-width` media query;
- a custom property `--accent` is defined on `:root` and used for the `h1` colour, set to `#0e8f7e`.

The checker loads your page at 400px and at 1024px wide.

## Objective
Write mobile-first media queries and theme with custom properties.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Layout</title>
  <style>
    .layout {
      display: grid;
      grid-template-columns: 220px 1fr;
      gap: 16px;
    }
  </style>
</head>
<body>
  <h1>Dashboard</h1>
  <div class="layout">
    <nav>Sidebar</nav>
    <main>Main content</main>
  </div>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Layout</title>
  <style>
    :root {
      --accent: #0e8f7e;
    }
    h1 {
      color: var(--accent);
    }
    .layout {
      display: grid;
      gap: 16px;
    }
    @media (min-width: 700px) {
      .layout {
        grid-template-columns: 220px 1fr;
      }
    }
  </style>
</head>
<body>
  <h1>Dashboard</h1>
  <div class="layout">
    <nav>Sidebar</nav>
    <main>Main content</main>
  </div>
</body>
</html>
```

## Explanation
The base rule gives one column (a grid with no column template has one track); the `min-width` query adds the sidebar column only when there is room. The heading reads its colour from `--accent`, so changing the theme is a one-line edit.

## Hints
1. Remove `grid-template-columns` from the base `.layout` rule.
2. Add it back inside `@media (min-width: 700px) { ... }`.
3. `:root { --accent: #0e8f7e; }` and `h1 { color: var(--accent); }`.

## Tests
```test name="Two columns on desktop"
getComputedStyle(document.querySelector(".layout")).gridTemplateColumns.split(" ").length === 2
```
```test name="One column at 400px"
new Promise(resolve => { const f = document.createElement("iframe"); f.style.width = "400px"; f.style.height = "300px"; f.srcdoc = document.documentElement.outerHTML; f.onload = () => { const cols = getComputedStyle(f.contentDocument.querySelector(".layout")).gridTemplateColumns.split(" ").length; f.remove(); resolve(cols === 1); }; document.body.append(f); })
```
```test name="Accent variable drives the heading"
getComputedStyle(document.documentElement).getPropertyValue("--accent").trim().toLowerCase() === "#0e8f7e" && getComputedStyle(document.querySelector("h1")).color === "rgb(14, 143, 126)"
```

## Checks
- require `@media\s*\(\s*min-width` Use a mobile-first min-width media query.
- require `var\(--accent\)` Read the colour from the custom property.
