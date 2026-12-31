---
id: web-proj-portfolio-2
title: "Portfolio 2/3: layout responsive"
---
## Description
Dai stile al portfolio in `style.css`:

- definisci i colori una sola volta su `:root` come proprietà personalizzate: `--bg`, `--text`, `--accent`, `--card`, e usale (sfondo/colore del `body`, sfondo delle schede, colore dei link);
- l'header è una riga flex con il nome e la navigazione agli estremi opposti;
- `.projects` è una **griglia** con uno spazio di 1rem: **una colonna** sotto i 768px e **tre colonne uguali** da 768px (usa una media query);
- le schede hanno padding e angoli arrotondati.

## Objective
Usare proprietà personalizzate, Flexbox e un layout Grid mobile first.

## Explanation
Le proprietà personalizzate centralizzano la palette (la tappa 3 le sostituisce per la modalità scura). La griglia parte con una colonna e passa a tre al breakpoint — mobile first, senza larghezze fisse.

## Hints
1. `:root { --bg: …; --text: …; --accent: …; --card: …; }` e `background: var(--bg)`.
2. `header { display: flex; justify-content: space-between; }`.
3. `.projects { display: grid; grid-template-columns: 1fr; gap: 1rem; }` più `@media (min-width: 768px) { … repeat(3, 1fr) }`.

## Test names
- Le proprietà personalizzate sono definite e usate
- Layout dell'header
- La griglia cambia con la larghezza
