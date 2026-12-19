---
id: html-ex-semantic-page
title: From div soup to semantics
kind: refactor
difficulty: intermediate
runtime: web
lesson: html-semantics
skills: html-semantics
---
## Description
This page is built only from `<div>`s. Refactor it so it uses semantic elements and **no `<div>` at all**:

- the top bar becomes a `<header>` containing a `<nav>` with a list of links;
- the content goes in a single `<main>` with an `<article>` whose title is the `<h1>`;
- the related links become an `<aside>` with an `<h2>`;
- the bottom becomes a `<footer>`.

Keep the visible text the same.

## Objective
Replace generic containers with landmark elements.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Blog</title></head>
<body>
  <div class="header">
    <div class="links"><a href="/">Home</a> <a href="/archive">Archive</a></div>
  </div>
  <div class="content">
    <div class="post">
      <div class="title">Learning HTML</div>
      <p>Semantic elements make pages easier to use.</p>
    </div>
    <div class="related">
      <div class="related-title">Related</div>
      <a href="/css">Learning CSS</a>
    </div>
  </div>
  <div class="footer">© 2026</div>
</body>
</html>
```

## Solution
```html file=index.html
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Blog</title></head>
<body>
  <header>
    <nav aria-label="Main">
      <ul>
        <li><a href="/">Home</a></li>
        <li><a href="/archive">Archive</a></li>
      </ul>
    </nav>
  </header>
  <main>
    <article>
      <h1>Learning HTML</h1>
      <p>Semantic elements make pages easier to use.</p>
    </article>
    <aside>
      <h2>Related</h2>
      <a href="/css">Learning CSS</a>
    </aside>
  </main>
  <footer>© 2026</footer>
</body>
</html>
```

## Explanation
Landmarks let screen-reader users jump between regions, headings give the page an outline, and navigation as a list announces how many links it contains.

## Hints
1. Map each `div` to its role: header, nav, main, article, aside, footer.
2. Titles become headings: the post title is the `<h1>`, the sidebar title an `<h2>`.
3. Put the nav links in `<ul>` / `<li>`.

## Tests
```test name="No divs left"
document.querySelectorAll("div").length === 0
```
```test name="Header with navigation list"
!!document.querySelector("header nav ul li a")
```
```test name="One main with an article titled by h1"
document.querySelectorAll("main").length === 1 && document.querySelector("main article h1")?.textContent.trim() === "Learning HTML"
```
```test name="Aside with heading"
document.querySelector("aside h2")?.textContent.trim() === "Related"
```
```test name="Footer"
document.querySelector("footer")?.textContent.includes("2026") === true
```
