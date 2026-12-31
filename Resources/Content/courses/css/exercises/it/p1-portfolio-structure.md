---
id: web-proj-portfolio-1
title: "Portfolio 1/3: struttura semantica"
---
## Description
Scrivi lo scheletro HTML di un portfolio in `index.html` (è collegato uno `style.css`):

- un `<header>` con un solo `<h1>` (il tuo nome) e un `<nav>` con link a `#about`, `#projects` e `#contact`;
- un `<main>` con `<section id="about">` e `<section id="projects">`, ciascuna che inizia con un `<h2>`;
- nei progetti, una `<ul class="projects">` con **tre** elementi `<li class="card">`, ciascuno con un titolo `<h3>`, un `<p>` e un attributo `data-tags` (tag separati da spazi);
- un `<footer id="contact">` con un link `mailto:`.

## Objective
Strutturare una pagina completa con elementi semantici.

## Explanation
Gli elementi di area (`header`, `nav`, `main`, `section`, `footer`) danno alla pagina una struttura su cui possono contare lettori di schermo, motori di ricerca e il tuo stesso CSS. `data-tags` memorizza informazioni che userà il JavaScript della tappa 3.

## Hints
1. Un solo `<h1>` nell'header; ogni sezione inizia con un `<h2>`.
2. I link di navigazione puntano agli id delle sezioni: `href="#projects"`.
3. Dai a ogni scheda `class="card"` e un attributo `data-tags`.

## Test names
- Aree della pagina
- Schema dei titoli
- Navigazione
- Schede dei progetti
- Link di contatto
