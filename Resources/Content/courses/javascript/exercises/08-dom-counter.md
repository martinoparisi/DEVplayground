---
id: js-ex-dom-counter
title: Click counter
kind: write
difficulty: beginner
runtime: web
lesson: js-dom
skills: js-dom
---
## Description
Complete `script.js` so the page works like this:

- clicking **+** (`#plus`) increases the number in `#value` by 1;
- clicking **Reset** (`#reset`) sets it back to 0;
- when the value is 10 or more, `#value` gets the class `high`; below 10 it must not have it.

The HTML and CSS are ready. Use the preview while you work; **Check** clicks the buttons for you.

## Objective
Select elements, handle click events and update text and classes.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Counter</title>
  <style>
    #value { font-size: 3rem; font-family: system-ui; }
    #value.high { color: crimson; }
  </style>
</head>
<body>
  <p id="value">0</p>
  <button id="plus">+</button>
  <button id="reset">Reset</button>
  <script src="script.js"></script>
</body>
</html>
```
```javascript file=script.js
// Select the elements and add click listeners.
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Counter</title>
  <style>
    #value { font-size: 3rem; font-family: system-ui; }
    #value.high { color: crimson; }
  </style>
</head>
<body>
  <p id="value">0</p>
  <button id="plus">+</button>
  <button id="reset">Reset</button>
  <script src="script.js"></script>
</body>
</html>
```
```javascript file=script.js
const value = document.querySelector("#value");
let count = 0;

function render() {
  value.textContent = count;
  value.classList.toggle("high", count >= 10);
}

document.querySelector("#plus").addEventListener("click", () => {
  count += 1;
  render();
});

document.querySelector("#reset").addEventListener("click", () => {
  count = 0;
  render();
});
```

## Explanation
Keeping the number in a variable and redrawing with one `render()` function avoids reading numbers back out of the page. `classList.toggle(name, force)` adds the class when `force` is true and removes it otherwise.

## Hints
1. Get the three elements with `document.querySelector("#...")`.
2. Keep a `count` variable; in each click handler update it and write it into `value.textContent`.
3. `value.classList.toggle("high", count >= 10)` sets or clears the class.

## Tests
```test name="Plus increments"
document.querySelector("#plus").click(); document.querySelector("#plus").click(); document.querySelector("#value").textContent.trim() === "2"
```
```test name="Reset"
document.querySelector("#plus").click(); document.querySelector("#reset").click(); document.querySelector("#value").textContent.trim() === "0"
```
```test name="High class at 10"
(() => { const plus = document.querySelector("#plus"); document.querySelector("#reset").click(); for (let i = 0; i < 9; i++) plus.click(); const before = document.querySelector("#value").classList.contains("high"); plus.click(); return !before && document.querySelector("#value").classList.contains("high"); })()
```
