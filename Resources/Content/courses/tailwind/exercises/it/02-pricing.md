---
id: tw-ex-pricing
title: Riga dei prezzi
---
## Description
Impagina la pagina dei prezzi con le utilità:

- `#plans` è una griglia con **3 colonne uguali** e uno spazio `gap-6` (1.5rem);
- ogni scheda `.plan` è una **colonna** flex (`flex flex-col`) con padding `p-6`;
- dentro ogni scheda, il `button` viene spinto in fondo con `mt-auto`;
- l'`header` è una riga flex con i due figli agli estremi opposti (`justify-between`) e centrati in verticale (`items-center`).

## Objective
Usare grid per la pagina e flexbox dentro i componenti.

## Explanation
Gli elementi di una griglia nella stessa riga si allungano alla stessa altezza. Rendere ogni scheda una colonna flex permette a `mt-auto` di assorbire lo spazio libero sopra il pulsante, così tutti i pulsanti si allineano in fondo anche se le descrizioni hanno lunghezze diverse.

## Hints
1. `#plans`: `grid grid-cols-3 gap-6`.
2. Schede: `flex flex-col p-6`; pulsanti: `mt-auto`.
3. Header: `flex items-center justify-between`.

## Test names
- Tre colonne uguali con spazio
- Pulsanti allineati in fondo
- L'header distribuisce i figli
