---
id: css-ex-flex-nav
title: Barra di navigazione con Flexbox
---
## Description
Dai stile all'header in `style.css` in modo che:

- il logo stia a **sinistra** e il menu a **destra**, sulla stessa riga, centrati in verticale (`.nav` è un contenitore flex con spazio in mezzo);
- le voci del menu siano disposte in **orizzontale** con uno spazio tra loro e **senza pallini**.

## Objective
Usare l'allineamento di Flexbox per una classica barra di navigazione.

## Explanation
Due contenitori flex: l'header distribuisce logo e menu con `space-between`, il menu allinea le sue voci con `gap`. `list-style: none` toglie i pallini e azzerare margin/padding toglie il rientro predefinito della lista.

## Hints
1. `.nav { display: flex; justify-content: space-between; align-items: center; }`
2. L'`ul` ha bisogno del suo `display: flex` e di un `gap`.
3. Togli i pallini con `list-style: none`.

## Test names
- L'header è un contenitore flex
- Logo a sinistra, menu a destra, stessa riga
- Voci del menu in riga
- Nessun pallino
