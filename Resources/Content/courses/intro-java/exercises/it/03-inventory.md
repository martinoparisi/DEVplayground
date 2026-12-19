---
id: java-ex-inventory
title: Inventario con una Map
---
## Description
Leggi i comandi finché l'input non termina:

- `add ARTICOLO QTA` — aumenta la giacenza di ARTICOLO;
- `remove ARTICOLO QTA` — la diminuisce, ma mai sotto zero (se non ce n'è abbastanza, togli quello che c'è);
- `report` — stampa ogni articolo con giacenza positiva in ordine alfabetico come `articolo: qta`, poi `---`.

## Objective
Usare una `TreeMap`, `merge` e `getOrDefault`.

## Explanation
Una `TreeMap` tiene le chiavi ordinate, quindi il report non ha bisogno di ordinamenti aggiuntivi. `merge(item, qty, Integer::sum)` inserisce o somma in una sola chiamata; `getOrDefault` gestisce gli articoli mai aggiunti.

## Hints
1. `Map<String, Integer> stock = new TreeMap<>();`
2. `stock.merge(item, qty, Integer::sum)` per `add`.
3. Limita con `Math.max(0, current - qty)` per `remove`; salta le voci a zero nel report.

## Test names
- Aggiunta, rimozione, report
- Articolo sconosciuto
