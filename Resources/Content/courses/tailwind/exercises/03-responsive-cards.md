---
id: tw-ex-responsive-cards
title: Responsive cards
kind: write
difficulty: intermediate
runtime: web
lesson: tw-variants
skills: tw-variants
---
## Description
Make `#cards` a grid that shows **1 column** on small screens, **2 columns from `md`** and **4 columns from `lg`**, with `gap-4`. Each `.card` link changes background on hover to `bg-sky-100` (default `bg-white`).

The checks load your page in frames of different widths.

## Objective
Use mobile-first breakpoint prefixes and a hover variant.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="p-4">
  <div id="cards" class="grid grid-cols-4 gap-4">
    <a class="card rounded-lg bg-white p-4 shadow" href="#">Alpha</a>
    <a class="card rounded-lg bg-white p-4 shadow" href="#">Beta</a>
    <a class="card rounded-lg bg-white p-4 shadow" href="#">Gamma</a>
    <a class="card rounded-lg bg-white p-4 shadow" href="#">Delta</a>
  </div>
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
<body class="p-4">
  <div id="cards" class="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-4">
    <a class="card rounded-lg bg-white p-4 shadow hover:bg-sky-100" href="#">Alpha</a>
    <a class="card rounded-lg bg-white p-4 shadow hover:bg-sky-100" href="#">Beta</a>
    <a class="card rounded-lg bg-white p-4 shadow hover:bg-sky-100" href="#">Gamma</a>
    <a class="card rounded-lg bg-white p-4 shadow hover:bg-sky-100" href="#">Delta</a>
  </div>
</body>
</html>
```

## Explanation
`grid-cols-1` is the mobile default; `md:grid-cols-2` and `lg:grid-cols-4` override it from 768px and 1024px upwards. The hover variant only adds a style for the hover state.

## Hints
1. Start from `grid grid-cols-1 gap-4`.
2. Add `md:grid-cols-2 lg:grid-cols-4`.
3. Add `hover:bg-sky-100` to each card.

## Tests
```test name="Columns change with the width"
(async () => {
  const columnsAt = width => new Promise(resolve => {
    const frame = document.createElement("iframe");
    frame.style.width = width + "px"; frame.style.height = "400px";
    frame.src = location.href;
    frame.onload = () => setTimeout(() => {
      const cols = frame.contentWindow.getComputedStyle(frame.contentDocument.getElementById("cards")).gridTemplateColumns.split(" ").length;
      frame.remove(); resolve(cols);
    }, 300);
    document.body.append(frame);
  });
  const [small, medium, large] = [await columnsAt(400), await columnsAt(900), await columnsAt(1200)];
  return small === 1 && medium === 2 && large === 4;
})()
```
```test name="Hover style"
[...document.querySelectorAll(".card")].every(c => c.classList.contains("hover:bg-sky-100") && c.classList.contains("bg-white"))
```
