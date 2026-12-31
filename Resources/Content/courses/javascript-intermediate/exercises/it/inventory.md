---
id: js2-ex-inventory
title: Giacenze con Map e Set
---
## Description
Un magazzino registra movimenti di merce come `{ sku: "mug", qty: 10 }` (`qty` negativa = articoli in uscita). Scrivi:

- `stockLevels(movements)` → una **`Map`** da SKU a quantità attuale, in ordine di prima apparizione, senza gli SKU con quantità esattamente 0;
- `restockList(levels, minimum)` → un array degli SKU con meno di `minimum` articoli, dalla quantità più bassa (parità: ordine alfabetico);
- `allTags(products)` → la lista ordinata dei tag distinti, dove ogni prodotto ha un array `tags`.

## Objective
Aggregare con Map e togliere i duplicati con Set.

## Explanation
`levels.get(sku) ?? 0` fa partire ogni SKU da zero; una Map mantiene l'ordine di inserimento e permette di cancellare voci durante l'iterazione. `[...levels]` trasforma la Map in coppie `[sku, qty]` che si possono filtrare e ordinare; `a - b || ...` ripiega sul nome solo quando le quantità sono pari. `flatMap` raccoglie ogni tag e un Set scarta i duplicati.

## Hints
1. `levels.set(sku, (levels.get(sku) ?? 0) + qty)` dentro un `for…of` sui movimenti.
2. Fai lo spread della Map in coppie: `[...levels].filter(([, qty]) => qty < minimum)`.
3. `[...new Set(products.flatMap(p => p.tags))].sort()`.

## Test names
- Giacenze e riordino
- Tag distinti
- Input vuoto
