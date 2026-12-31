---
id: css-ex-grid-cards
title: Griglia di schede responsive
---
## Description
Trasforma `.cards` in una griglia che contenga **il maggior numero possibile di colonne con ogni scheda larga almeno 200px**, tutte le colonne uguali, con uno spazio di almeno 12px — e **senza media query**.

## Objective
Usare `repeat(auto-fill, minmax())` per le griglie responsive.

## Explanation
`auto-fill` crea tante tracce quante ne entrano; `minmax(200px, 1fr)` tiene ciascuna larga almeno 200px e fa dividere loro in parti uguali lo spazio avanzato. Il layout si adatta a qualsiasi larghezza senza breakpoint.

## Hints
1. Inizia con `display: grid` su `.cards`.
2. `grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));`
3. Aggiungi `gap: 16px;`.

## Test names
- Contenitore grid
- Diverse colonne uguali alla larghezza desktop
- Spazio di almeno 12px
