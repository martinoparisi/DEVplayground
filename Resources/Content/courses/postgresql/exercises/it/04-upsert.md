---
id: pg-ex-upsert
title: Rifornire con un upsert
---
## Description
Il codice di partenza crea `stock(sku primary key, quantity, updated)`. Arriva una consegna: `mug` +6, `pen` +20, `lamp` +2. Scrivi **una sola** istruzione `INSERT … ON CONFLICT` che aggiunga le quantità consegnate alle righe esistenti (impostando `updated = true`) e inserisca i nuovi SKU (anche loro con `updated = true`). Poi restituisci tutte le righe ordinate per `sku`.

## Objective
Usare ON CONFLICT con EXCLUDED per unire i dati in modo atomico.

## Explanation
Le righe che vanno in conflitto sulla chiave primaria vengono aggiornate usando `EXCLUDED` (i valori che hai provato a inserire); le altre vengono inserite. Una sola istruzione, nessuna race tra «controllo» e «scrittura».

## Hints
1. Inserisci tutte e tre le consegne in un'unica lista `VALUES`.
2. `ON CONFLICT (sku) DO UPDATE SET quantity = stock.quantity + EXCLUDED.quantity, updated = true`.
3. `cup` deve restare intatto.

## Test names
- Giacenze unite
