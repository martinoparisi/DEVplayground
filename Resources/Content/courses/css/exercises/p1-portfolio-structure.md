---
id: web-proj-portfolio-1
title: "Portfolio 1/3: semantic structure"
kind: project
difficulty: beginner
runtime: web
project: web-proj-portfolio
skills: web-project
---
## Description
Write the HTML skeleton of a portfolio in `index.html` (a `style.css` is linked):

- a `<header>` with one `<h1>` (your name) and a `<nav>` with links to `#about`, `#projects` and `#contact`;
- a `<main>` with `<section id="about">` and `<section id="projects">`, each starting with an `<h2>`;
- in projects, a `<ul class="projects">` with **three** `<li class="card">` items, each with an `<h3>` title, a `<p>` and a `data-tags` attribute (space-separated tags);
- a `<footer id="contact">` with a `mailto:` link.

## Objective
Structure a complete page with semantic elements.

## Starter
```html file=index.html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Portfolio</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <div class="header">My name</div>
  <div class="projects"></div>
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
body { font-family: system-ui, sans-serif; margin: 0; line-height: 1.5; }
header, main, footer { padding: 1rem 2rem; }
```

## Explanation
Landmark elements (`header`, `nav`, `main`, `section`, `footer`) give the page a structure that screen readers, search engines and your own CSS can rely on. `data-tags` stores information that the JavaScript in milestone 3 will use.

## Hints
1. One `<h1>` in the header; each section starts with an `<h2>`.
2. Navigation links point to the section ids: `href="#projects"`.
3. Give every card `class="card"` and a `data-tags` attribute.

## Tests
```test name="Landmarks"
["header", "header nav", "main", "main section#about", "main section#projects", "footer#contact"].every(s => document.querySelector(s))
```
```test name="Headings outline"
document.querySelectorAll("h1").length === 1 && [...document.querySelectorAll("main section")].every(s => s.firstElementChild && s.firstElementChild.tagName === "H2")
```
```test name="Navigation"
["#about", "#projects", "#contact"].every(h => document.querySelector(`nav a[href="${h}"]`))
```
```test name="Project cards"
(() => { const cards = [...document.querySelectorAll("ul.projects > li.card")]; return cards.length === 3 && cards.every(c => c.querySelector("h3") && c.querySelector("p") && c.dataset.tags && c.dataset.tags.trim().length > 0); })()
```
```test name="Contact link"
Boolean(document.querySelector('footer a[href^="mailto:"]'))
```
