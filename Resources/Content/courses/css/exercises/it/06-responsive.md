---
id: css-ex-responsive
title: Layout mobile first con una variabile di tema
---
## Description
Modifica lo `<style>` in `index.html` in modo che:

- `.layout` sia a **una colonna** sugli schermi stretti e diventi a **due colonne** (barra laterale + contenuto) **da 700px in su**, scritto mobile first con una media query `min-width`;
- una proprietà personalizzata `--accent` sia definita su `:root` e usata per il colore dell'`h1`, con valore `#0e8f7e`.

Il controllo carica la tua pagina a 400px e a 1024px di larghezza.

## Objective
Scrivere media query mobile first e gestire il tema con le proprietà personalizzate.

## Explanation
La regola di base dà una colonna (una griglia senza modello di colonne ha una sola traccia); la query `min-width` aggiunge la colonna laterale solo quando c'è spazio. Il titolo legge il colore da `--accent`, quindi cambiare tema è una modifica di una riga.

## Hints
1. Togli `grid-template-columns` dalla regola di base di `.layout`.
2. Rimettilo dentro `@media (min-width: 700px) { ... }`.
3. `:root { --accent: #0e8f7e; }` e `h1 { color: var(--accent); }`.

## Test names
- Due colonne su desktop
- Una colonna a 400px
- La variabile accent guida il titolo
