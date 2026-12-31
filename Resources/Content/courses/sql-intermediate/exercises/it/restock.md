---
id: sql2-ex-restock
title: Registrare una consegna con un upsert
---
## Description
È arrivata una consegna di cancelleria: il prodotto 12 (`Notebook (dotted)`, 100 unità, nuovo prezzo 6.90), il prodotto 14 (`Sticky notes`, 50 unità, prezzo 3.20) e un nuovo prodotto 15 (`Whiteboard markers`, 30 unità, prezzo 7.80), tutti nella categoria `Stationery`. Scrivi **una sola** istruzione `INSERT … ON CONFLICT` che inserisca i prodotti nuovi e, per quelli esistenti, **aggiunga** le unità consegnate alla giacenza e imposti il prezzo consegnato. L'istruzione deve terminare con `RETURNING id, name, price, stock`.

## Objective
Inserire o aggiornare in una sola istruzione e rileggere il risultato.

## Explanation
L'`INSERT` semplice fallisce sugli id esistenti. `ON CONFLICT (id) DO UPDATE` trasforma quelle collisioni in aggiornamenti, in cui `stock` è il valore attuale ed `excluded.stock` la quantità consegnata. `RETURNING` riporta lo stato finale di ogni riga toccata nello stesso giro.

## Hints
1. Mantieni l'`INSERT … VALUES`; aggiungi `ON CONFLICT (id) DO UPDATE SET …`.
2. `stock = stock + excluded.stock, price = excluded.price`.
3. Termina con `RETURNING id, name, price, stock`.

## Test names
- Righe di RETURNING
- La cancelleria dopo la consegna
