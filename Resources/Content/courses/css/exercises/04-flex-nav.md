---
id: css-ex-flex-nav
title: Navigation bar with Flexbox
kind: write
difficulty: beginner
runtime: web
lesson: css-flexbox
skills: css-flex
---
## Description
Style the header in `style.css` so that:

- the logo sits on the **left** and the menu on the **right**, on one line, vertically centred (`.nav` is a flex container with space between);
- the menu items are laid out **horizontally** with a gap and **no bullets**.

## Objective
Use Flexbox alignment for a classic navigation bar.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Nav</title><link rel="stylesheet" href="style.css"></head>
<body>
  <header class="nav">
    <a class="logo" href="#">DevBlog</a>
    <ul class="menu">
      <li><a href="#">Articles</a></li>
      <li><a href="#">Projects</a></li>
      <li><a href="#">About</a></li>
    </ul>
  </header>
</body>
</html>
```
```css file=style.css
.nav {
  padding: 12px 20px;
  background: #0f172a;
}

.nav a {
  color: white;
}
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Nav</title><link rel="stylesheet" href="style.css"></head>
<body>
  <header class="nav">
    <a class="logo" href="#">DevBlog</a>
    <ul class="menu">
      <li><a href="#">Articles</a></li>
      <li><a href="#">Projects</a></li>
      <li><a href="#">About</a></li>
    </ul>
  </header>
</body>
</html>
```
```css file=style.css
.nav {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 20px;
  background: #0f172a;
}

.nav a {
  color: white;
}

.menu {
  display: flex;
  gap: 16px;
  list-style: none;
  margin: 0;
  padding: 0;
}
```

## Explanation
Two flex containers: the header distributes the logo and the menu with `space-between`, the menu lines up its items with `gap`. `list-style: none` removes the bullets and resetting margin/padding removes the list's default indentation.

## Hints
1. `.nav { display: flex; justify-content: space-between; align-items: center; }`
2. The `ul` needs its own `display: flex` and a `gap`.
3. Remove bullets with `list-style: none`.

## Tests
```test name="Header is a flex container"
getComputedStyle(document.querySelector(".nav")).display === "flex"
```
```test name="Logo left, menu right, same line"
(() => { const logo = document.querySelector(".logo").getBoundingClientRect(); const last = document.querySelector(".menu li:last-child").getBoundingClientRect(); const nav = document.querySelector(".nav").getBoundingClientRect(); return logo.left < nav.left + 40 && last.right > nav.right - 40 && Math.abs((logo.top + logo.bottom) / 2 - (last.top + last.bottom) / 2) < 4; })()
```
```test name="Menu items in a row"
(() => { const items = Array.from(document.querySelectorAll(".menu li")).map(li => li.getBoundingClientRect()); return items.every(r => Math.abs(r.top - items[0].top) < 2) && items[1].left > items[0].right; })()
```
```test name="No bullets"
getComputedStyle(document.querySelector(".menu li")).listStyleType === "none" || getComputedStyle(document.querySelector(".menu")).listStyleType === "none"
```
