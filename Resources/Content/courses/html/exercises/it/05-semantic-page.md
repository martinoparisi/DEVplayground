---
id: html-ex-semantic-page
title: Dalla zuppa di div alla semantica
---
## Description
Questa pagina è costruita solo con `<div>`. Rifattorizzala in modo che usi elementi semantici e **nessun `<div>`**:

- la barra in alto diventa un `<header>` che contiene un `<nav>` con una lista di link;
- il contenuto va in un unico `<main>` con un `<article>` il cui titolo è l'`<h1>`;
- i link correlati diventano un `<aside>` con un `<h2>`;
- la parte in basso diventa un `<footer>`.

Mantieni uguale il testo visibile.

## Objective
Sostituire i contenitori generici con gli elementi di area.

## Explanation
Le aree permettono a chi usa un lettore di schermo di saltare tra le regioni, i titoli danno uno schema alla pagina, e la navigazione come lista annuncia quanti link contiene.

## Hints
1. Associa ogni `div` al suo ruolo: header, nav, main, article, aside, footer.
2. I titoli diventano heading: il titolo del post è l'`<h1>`, quello della barra laterale un `<h2>`.
3. Metti i link di navigazione in `<ul>` / `<li>`.

## Test names
- Nessun div rimasto
- Header con lista di navigazione
- Un solo main con un article titolato da h1
- Aside con titolo
- Footer
