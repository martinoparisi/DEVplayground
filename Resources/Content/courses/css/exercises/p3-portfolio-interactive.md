---
id: web-proj-portfolio-3
title: "Portfolio 3/3: filters and dark mode"
kind: project
difficulty: intermediate
runtime: web
project: web-proj-portfolio
skills: web-project
---
## Description
The HTML now has a `#theme` button, filter buttons `.filters button[data-filter]` (`all`, `math`, `music`) and loads `script.js`. Implement:

1. **Filters**: clicking a filter shows only the cards whose `data-tags` include that tag (`all` shows everything) by setting `hidden` on the others; the clicked button gets `aria-pressed="true"`, the others `"false"`.
2. **Dark mode**: the `#theme` button toggles `data-theme="dark"`/`"light"` on `<html>`, saves the choice in `localStorage` (key `theme`) and restores it on load. Its text is `Dark mode` in light theme and `Light mode` in dark theme.
3. In `style.css`, `:root[data-theme="dark"]` redefines the four color variables.

## Objective
Enhance a working page with JavaScript, state in the DOM and persistence.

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
    <button id="theme" type="button">Dark mode</button>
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
      <div class="filters">
        <button type="button" data-filter="all" aria-pressed="true">All</button>
        <button type="button" data-filter="math" aria-pressed="false">Math</button>
        <button type="button" data-filter="music" aria-pressed="false">Music</button>
      </div>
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
  <script src="script.js"></script>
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
```javascript file=script.js
// Filters and dark mode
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
    <button id="theme" type="button">Dark mode</button>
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
      <div class="filters">
        <button type="button" data-filter="all" aria-pressed="true">All</button>
        <button type="button" data-filter="math" aria-pressed="false">Math</button>
        <button type="button" data-filter="music" aria-pressed="false">Music</button>
      </div>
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
  <script src="script.js"></script>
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
:root[data-theme="dark"] {
  --bg: #0f172a;
  --text: #e2e8f0;
  --accent: #5eead4;
  --card: #1e293b;
}
.filters { display: flex; gap: .5rem; margin-bottom: 1rem; }
.filters button[aria-pressed="true"] { background: var(--accent); color: var(--bg); }
```
```javascript file=script.js
const root = document.documentElement;
const toggle = document.getElementById("theme");
const buttons = document.querySelectorAll(".filters button");
const cards = document.querySelectorAll(".card");

function applyTheme(theme) {
  root.dataset.theme = theme;
  toggle.textContent = theme === "dark" ? "Light mode" : "Dark mode";
}

applyTheme(localStorage.getItem("theme") === "dark" ? "dark" : "light");

toggle.addEventListener("click", () => {
  const next = root.dataset.theme === "dark" ? "light" : "dark";
  localStorage.setItem("theme", next);
  applyTheme(next);
});

buttons.forEach(button => {
  button.addEventListener("click", () => {
    const tag = button.dataset.filter;
    buttons.forEach(b => b.setAttribute("aria-pressed", String(b === button)));
    cards.forEach(card => {
      card.hidden = tag !== "all" && !card.dataset.tags.split(" ").includes(tag);
    });
  });
});
```

## Explanation
Because colors were variables, dark mode is just a second set of values selected by an attribute on `<html>`. Filtering toggles the standard `hidden` attribute, and `aria-pressed` tells assistive technologies which filter is active. Without JavaScript the page still shows every project.

## Hints
1. Toggle `document.documentElement.dataset.theme` and store it with `localStorage.setItem("theme", …)`.
2. On load, read `localStorage.getItem("theme")` and apply it.
3. For filters: `card.hidden = tag !== "all" && !card.dataset.tags.split(" ").includes(tag)`.

## Tests
```test name="Filtering"
(() => {
  const click = f => document.querySelector(`.filters button[data-filter="${f}"]`).click();
  const visible = () => [...document.querySelectorAll(".card")].filter(c => !c.hidden).length;
  click("music"); const music = visible();
  const pressed = document.querySelector('[data-filter="music"]').getAttribute("aria-pressed") === "true" && document.querySelector('[data-filter="all"]').getAttribute("aria-pressed") === "false";
  click("math"); const math = visible();
  click("all");
  return music === 1 && math === 2 && visible() === 3 && pressed;
})()
```
```test name="Dark mode toggles and persists"
(() => {
  const button = document.getElementById("theme");
  const startLight = document.documentElement.dataset.theme !== "dark";
  button.click();
  const dark = document.documentElement.dataset.theme === "dark" && localStorage.getItem("theme") === "dark" && button.textContent === "Light mode";
  const darkBg = getComputedStyle(document.body).backgroundColor;
  button.click();
  const light = document.documentElement.dataset.theme === "light" && button.textContent === "Dark mode";
  return startLight && dark && light && darkBg !== getComputedStyle(document.body).backgroundColor;
})()
```
