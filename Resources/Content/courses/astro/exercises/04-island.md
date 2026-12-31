---
id: astro-ex-island
title: A tab island
kind: write
difficulty: intermediate
runtime: web
lesson: astro-islands
skills: astro-islands
---
## Description
The page's HTML is already rendered (as Astro would output it): a `<tab-group>` with three `button[data-tab]` and three `section[data-panel]`, all panels visible. Write the island script that enhances it:

- define the custom element `tab-group`; when connected it shows only the first panel (`hidden` on the others) and marks the first button with `aria-selected="true"` (the others `"false"`);
- clicking a button shows its panel and updates `aria-selected`.

The rest of the page must keep working without JavaScript (that's why the HTML contains all panels).

## Objective
Hydrate server-rendered HTML with a small script — an island.

## Starter
```html file=index.html
<!doctype html>
<html>
<head><meta charset="utf-8"><title>Docs</title></head>
<body>
  <h1>Install</h1>
  <tab-group>
    <button data-tab="npm">npm</button>
    <button data-tab="pnpm">pnpm</button>
    <button data-tab="yarn">yarn</button>
    <section data-panel="npm">npm create astro@latest</section>
    <section data-panel="pnpm">pnpm create astro@latest</section>
    <section data-panel="yarn">yarn create astro</section>
  </tab-group>
  <script src="island.js"></script>
</body>
</html>
```
```javascript file=island.js
// Enhance <tab-group> here.
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head><meta charset="utf-8"><title>Docs</title></head>
<body>
  <h1>Install</h1>
  <tab-group>
    <button data-tab="npm">npm</button>
    <button data-tab="pnpm">pnpm</button>
    <button data-tab="yarn">yarn</button>
    <section data-panel="npm">npm create astro@latest</section>
    <section data-panel="pnpm">pnpm create astro@latest</section>
    <section data-panel="yarn">yarn create astro</section>
  </tab-group>
  <script src="island.js"></script>
</body>
</html>
```
```javascript file=island.js
customElements.define("tab-group", class extends HTMLElement {
  connectedCallback() {
    this.buttons = [...this.querySelectorAll("button[data-tab]")];
    this.panels = [...this.querySelectorAll("section[data-panel]")];
    this.buttons.forEach(button => button.addEventListener("click", () => this.select(button.dataset.tab)));
    this.select(this.buttons[0]?.dataset.tab);
  }

  select(name) {
    this.buttons.forEach(b => b.setAttribute("aria-selected", String(b.dataset.tab === name)));
    this.panels.forEach(p => { p.hidden = p.dataset.panel !== name; });
  }
});
```

## Explanation
The HTML is complete and readable without JavaScript. The custom element upgrades it when the script runs — the same progressive-enhancement idea as an Astro island, just without a framework.

## Hints
1. `customElements.define("tab-group", class extends HTMLElement { connectedCallback() { … } })`.
2. Collect buttons and panels with `querySelectorAll` and write a `select(name)` method.
3. Toggle `panel.hidden` and `aria-selected` for every element in `select`.

## Tests
```test name="First tab selected after hydration"
(() => {
  const panels = [...document.querySelectorAll("section[data-panel]")];
  const buttons = [...document.querySelectorAll("button[data-tab]")];
  return panels.map(p => p.hidden).join() === "false,true,true" && buttons.map(b => b.getAttribute("aria-selected")).join() === "true,false,false";
})()
```
```test name="Clicking switches panels"
(() => {
  document.querySelector('button[data-tab="yarn"]').click();
  const visible = [...document.querySelectorAll("section[data-panel]")].filter(p => !p.hidden).map(p => p.dataset.panel);
  return visible.join() === "yarn" && document.querySelector('button[data-tab="yarn"]').getAttribute("aria-selected") === "true";
})()
```
