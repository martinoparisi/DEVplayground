---
id: tw-ex-pricing
title: Pricing row
kind: write
difficulty: intermediate
runtime: web
lesson: tw-layout
skills: tw-layout
---
## Description
Lay out the pricing page with utilities:

- `#plans` is a grid with **3 equal columns** and a gap of `gap-6` (1.5rem);
- each `.plan` card is a flex **column** (`flex flex-col`) with padding `p-6`;
- inside each card, the `button` is pushed to the bottom with `mt-auto`;
- the `header` is a flex row with its two children at opposite ends (`justify-between`) and vertically centered (`items-center`).

## Objective
Use grid for the page and flexbox inside components.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="bg-slate-50 p-8">
  <header>
    <h1 class="text-2xl font-bold">Plans</h1>
    <a href="#">Compare</a>
  </header>
  <section id="plans">
    <article class="plan bg-white"><h2>Free</h2><p>For learning.</p><button>Choose</button></article>
    <article class="plan bg-white"><h2>Pro</h2><p>For people who build things every day and need more.</p><button>Choose</button></article>
    <article class="plan bg-white"><h2>Team</h2><p>For groups.</p><button>Choose</button></article>
  </section>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="bg-slate-50 p-8">
  <header class="mb-6 flex items-center justify-between">
    <h1 class="text-2xl font-bold">Plans</h1>
    <a href="#">Compare</a>
  </header>
  <section id="plans" class="grid grid-cols-3 gap-6">
    <article class="plan flex flex-col rounded-xl bg-white p-6 shadow"><h2>Free</h2><p>For learning.</p><button class="mt-auto">Choose</button></article>
    <article class="plan flex flex-col rounded-xl bg-white p-6 shadow"><h2>Pro</h2><p>For people who build things every day and need more.</p><button class="mt-auto">Choose</button></article>
    <article class="plan flex flex-col rounded-xl bg-white p-6 shadow"><h2>Team</h2><p>For groups.</p><button class="mt-auto">Choose</button></article>
  </section>
</body>
</html>
```

## Explanation
Grid items in the same row stretch to the same height. Making each card a flex column lets `mt-auto` absorb the free space above the button, so all buttons line up at the bottom even though the descriptions have different lengths.

## Hints
1. `#plans`: `grid grid-cols-3 gap-6`.
2. Cards: `flex flex-col p-6`; buttons: `mt-auto`.
3. Header: `flex items-center justify-between`.

## Tests
```test name="Three equal columns with a gap"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const s = getComputedStyle(document.getElementById("plans"));
  const widths = [...document.querySelectorAll(".plan")].map(p => Math.round(p.getBoundingClientRect().width));
  return s.display === "grid" && s.columnGap === "24px" && new Set(widths).size === 1;
})()
```
```test name="Buttons aligned at the bottom"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const bottoms = [...document.querySelectorAll(".plan button")].map(b => Math.round(b.getBoundingClientRect().bottom));
  const cards = [...document.querySelectorAll(".plan")];
  return new Set(bottoms).size === 1 && cards.every(c => getComputedStyle(c).flexDirection === "column" && parseFloat(getComputedStyle(c).paddingTop) === 24);
})()
```
```test name="Header spreads its children"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const s = getComputedStyle(document.querySelector("header"));
  return s.display === "flex" && s.justifyContent === "space-between" && s.alignItems === "center";
})()
```
