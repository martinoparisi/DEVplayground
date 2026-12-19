---
id: tw-ex-theme
title: A brand theme
kind: write
difficulty: intermediate
runtime: web
lesson: tw-theme
skills: tw-theme
---
## Description
Add a `<style type="text/tailwindcss">` block with an `@theme` that defines `--color-brand: #7c3aed;`. Then:

- give the `h1` the class `text-brand`;
- create a `.btn-brand` component class with `@apply` (inside `@layer components`) that uses `bg-brand`, `text-white`, `rounded-lg`, `px-4` and `py-2`, and use it on the button.

## Objective
Define a theme token and extract a reusable component class.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <script src="dplib://tailwind.js"></script>
</head>
<body class="p-8">
  <h1 class="text-3xl font-bold">Brand page</h1>
  <button>Buy now</button>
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
  <style type="text/tailwindcss">
    @theme {
      --color-brand: #7c3aed;
    }
    @layer components {
      .btn-brand { @apply rounded-lg bg-brand px-4 py-2 text-white; }
    }
  </style>
</head>
<body class="p-8">
  <h1 class="text-3xl font-bold text-brand">Brand page</h1>
  <button class="btn-brand">Buy now</button>
</body>
</html>
```

## Explanation
`--color-brand` in `@theme` makes Tailwind generate `text-brand` and `bg-brand`. The `.btn-brand` class bundles the button's utilities so the same look can be reused with one class.

## Hints
1. Put `@theme { --color-brand: #7c3aed; }` in a `<style type="text/tailwindcss">` block.
2. `@layer components { .btn-brand { @apply ...; } }`.
3. Use `text-brand` on the heading and `btn-brand` on the button.

## Tests
```test name="Heading uses the brand color"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle(); return getComputedStyle(document.querySelector("h1")).color === "rgb(124, 58, 237)"; })()
```
```test name="Button component"
(async () => { const settle = () => new Promise(r => setTimeout(r, 150)); await settle();
  const b = document.querySelector("button"), s = getComputedStyle(b);
  return b.classList.contains("btn-brand") && s.backgroundColor === "rgb(124, 58, 237)" && s.color === "rgb(255, 255, 255)" && parseFloat(s.paddingLeft) === 16;
})()
```
