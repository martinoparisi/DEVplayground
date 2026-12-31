---
id: web-proj-portfolio-2
title: "Portfolio 2/3: responsive layout"
kind: project
difficulty: intermediate
runtime: web
project: web-proj-portfolio
skills: css-grid, css-responsive
---
## Description
Style the portfolio in `style.css`:

- define the colors once on `:root` as custom properties: `--bg`, `--text`, `--accent`, `--card`, and use them (`body` background/color, card background, link color);
- the header is a flex row with the name and the navigation at opposite ends;
- `.projects` is a **grid** with a 1rem gap: **one column** below 768px and **three equal columns** from 768px (use a media query);
- cards have padding and rounded corners.

## Objective
Use custom properties, Flexbox and a mobile-first Grid layout.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Ada Lovelace — Portfolio</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header>
    <h1>Ada Lovelace</h1>
    <nav>
      <a href="#about">About</a>
      <a href="#projects">Projects</a>
      <a href="#contact">Contact</a>
    </nav>
  </header>
  <main>
    <section id="about">
      <h2>About</h2>
      <p>I write programs for engines that do not exist yet.</p>
    </section>
    <section id="projects">
      <h2>Projects</h2>
      <ul class="projects">
        <li class="card" data-tags="math"><h3>Bernoulli numbers</h3><p>The first published algorithm.</p></li>
        <li class="card" data-tags="music math"><h3>Composing engine</h3><p>Music from symbols.</p></li>
        <li class="card" data-tags="writing"><h3>Notes</h3><p>Commentary on the Analytical Engine.</p></li>
      </ul>
    </section>
  </main>
  <footer id="contact">
    <p>Contact: <a href="mailto:ada@example.com">ada@example.com</a></p>
  </footer>
</body>
</html>
```
```css file=style.css
body { font-family: system-ui, sans-serif; margin: 0; line-height: 1.5; }
header, main, footer { padding: 1rem 2rem; }
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Ada Lovelace — Portfolio</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header>
    <h1>Ada Lovelace</h1>
    <nav>
      <a href="#about">About</a>
      <a href="#projects">Projects</a>
      <a href="#contact">Contact</a>
    </nav>
  </header>
  <main>
    <section id="about">
      <h2>About</h2>
      <p>I write programs for engines that do not exist yet.</p>
    </section>
    <section id="projects">
      <h2>Projects</h2>
      <ul class="projects">
        <li class="card" data-tags="math"><h3>Bernoulli numbers</h3><p>The first published algorithm.</p></li>
        <li class="card" data-tags="music math"><h3>Composing engine</h3><p>Music from symbols.</p></li>
        <li class="card" data-tags="writing"><h3>Notes</h3><p>Commentary on the Analytical Engine.</p></li>
      </ul>
    </section>
  </main>
  <footer id="contact">
    <p>Contact: <a href="mailto:ada@example.com">ada@example.com</a></p>
  </footer>
</body>
</html>
```
```css file=style.css
:root {
  --bg: #ffffff;
  --text: #1f2933;
  --accent: #0f766e;
  --card: #f1f5f9;
}
body { font-family: system-ui, sans-serif; margin: 0; line-height: 1.5; background: var(--bg); color: var(--text); }
header, main, footer { padding: 1rem 2rem; }
header { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; }
nav a { color: var(--accent); margin-left: 1rem; }
.projects { list-style: none; padding: 0; display: grid; grid-template-columns: 1fr; gap: 1rem; }
.card { background: var(--card); padding: 1rem; border-radius: 12px; }
@media (min-width: 768px) {
  .projects { grid-template-columns: repeat(3, 1fr); }
}
```

## Explanation
Custom properties centralise the palette (milestone 3 swaps them for dark mode). The grid starts with one column and switches to three at the breakpoint — mobile-first, without fixed widths.

## Hints
1. `:root { --bg: …; --text: …; --accent: …; --card: …; }` and `background: var(--bg)`.
2. `header { display: flex; justify-content: space-between; }`.
3. `.projects { display: grid; grid-template-columns: 1fr; gap: 1rem; }` plus `@media (min-width: 768px) { … repeat(3, 1fr) }`.

## Tests
```test name="Custom properties are defined and used"
(() => { const root = getComputedStyle(document.documentElement); const vars = ["--bg", "--text", "--accent", "--card"].every(v => root.getPropertyValue(v).trim() !== ""); const card = getComputedStyle(document.querySelector(".card")).backgroundColor; return vars && card !== "rgba(0, 0, 0, 0)"; })()
```
```test name="Header layout"
(() => { const s = getComputedStyle(document.querySelector("header")); return s.display === "flex" && s.justifyContent === "space-between"; })()
```
```test name="Grid changes with the width"
(async () => {
  const columnsAt = width => new Promise(resolve => {
    const frame = document.createElement("iframe");
    frame.style.width = width + "px"; frame.style.height = "600px"; frame.src = location.href;
    frame.onload = () => setTimeout(() => {
      const s = frame.contentWindow.getComputedStyle(frame.contentDocument.querySelector(".projects"));
      const values = [s.display, s.gridTemplateColumns.split(" ").length, s.rowGap];
      frame.remove(); resolve(values);
    }, 300);
    document.body.append(frame);
  });
  const [narrow, wide] = [await columnsAt(500), await columnsAt(1000)];
  return narrow[0] === "grid" && narrow[1] === 1 && wide[1] === 3 && wide[2] === "16px";
})()
```
