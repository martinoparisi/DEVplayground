---
id: sql-ex-above-average
title: I grandi acquirenti
---
## Description
Trova i clienti la cui spesa totale sugli ordini **consegnati** è **sopra la media** della spesa totale dei clienti con ordini consegnati. Restituisci `name` e `spent` (arrotondato a 2 decimali).

Suggerimento: calcola prima la spesa di ogni cliente, poi confrontala con la media di quei totali.

## Objective
Strutturare una domanda in più passi con una CTE o una subquery.

## Explanation
La CTE calcola un totale per cliente. Confrontare ogni totale con `(SELECT AVG(spent) FROM spend)` usa due volte lo stesso risultato intermedio — esattamente ciò che le CTE rendono facile.

## Hints
1. Passo 1: totale per cliente dagli ordini consegnati (unisci orders e order_items, GROUP BY cliente).
2. Dai un nome a quel risultato con `WITH spend AS (...)`.
3. Unisci `spend` con `customers` e tieni le righe in cui `spent > (SELECT AVG(spent) FROM spend)`.

## Test names
- Clienti sopra la media
