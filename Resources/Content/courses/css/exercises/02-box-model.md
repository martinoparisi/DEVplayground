---
id: css-ex-box-model
title: Exactly 300 pixels
kind: fix
difficulty: beginner
runtime: web
lesson: css-box-model
skills: css-box
---
## Description
The `.card` must be **exactly 300px wide on screen** while keeping its 20px padding and 2px border, and it must be **horizontally centred** on the page. Right now it is wider than 300px and stuck to the left. Fix `style.css`.

## Objective
Control box sizes with `box-sizing` and centre blocks with auto margins.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Card</title><link rel="stylesheet" href="style.css"></head>
<body>
  <div class="card">I should be exactly 300px wide, centred.</div>
</body>
</html>
```
```css file=style.css
.card {
  width: 300px;
  padding: 20px;
  border: 2px solid teal;
}
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Card</title><link rel="stylesheet" href="style.css"></head>
<body>
  <div class="card">I should be exactly 300px wide, centred.</div>
</body>
</html>
```
```css file=style.css
*, *::before, *::after {
  box-sizing: border-box;
}

.card {
  width: 300px;
  padding: 20px;
  border: 2px solid teal;
  margin: 0 auto;
}
```

## Explanation
With `content-box`, the rendered width is 300 + 40 + 4 = 344px. `border-box` makes `width` include padding and border. `margin: 0 auto` splits the remaining horizontal space equally.

## Hints
1. Measure: what is 300 + padding + border with the default box sizing?
2. `box-sizing: border-box` makes the width include padding and border.
3. Equal automatic left and right margins centre a block with a fixed width.

## Tests
```test name="Rendered width is 300px"
Math.round(document.querySelector(".card").getBoundingClientRect().width) === 300
```
```test name="Padding and border kept"
(() => { const s = getComputedStyle(document.querySelector(".card")); return s.paddingLeft === "20px" && s.borderLeftWidth === "2px"; })()
```
```test name="Centred"
(() => { const r = document.querySelector(".card").getBoundingClientRect(); return Math.abs((r.left + r.right) / 2 - document.documentElement.clientWidth / 2) < 2; })()
```
