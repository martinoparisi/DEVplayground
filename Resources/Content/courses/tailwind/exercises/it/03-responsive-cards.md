---
id: tw-ex-responsive-cards
title: Schede responsive
---
## Description
Rendi `#cards` una griglia che mostri **1 colonna** sugli schermi piccoli, **2 colonne da `md`** e **4 colonne da `lg`**, con `gap-4`. Ogni link `.card` cambia sfondo al passaggio del mouse in `bg-sky-100` (predefinito `bg-white`).

I controlli caricano la tua pagina in riquadri di larghezze diverse.

## Objective
Usare i prefissi dei breakpoint mobile first e una variante hover.

## Explanation
`grid-cols-1` è il valore predefinito per mobile; `md:grid-cols-2` e `lg:grid-cols-4` lo sovrascrivono da 768px e 1024px in su. La variante hover aggiunge solo uno stile per lo stato hover.

## Hints
1. Parti da `grid grid-cols-1 gap-4`.
2. Aggiungi `md:grid-cols-2 lg:grid-cols-4`.
3. Aggiungi `hover:bg-sky-100` a ogni scheda.

## Test names
- Le colonne cambiano con la larghezza
- Stile al passaggio del mouse
