---
id: sql2-ex-calendar
title: Calendario delle iscrizioni
---
## Description
Costruisci un report con **ogni mese del 2025** (`2025-01` … `2025-12`), anche i mesi senza iscrizioni. Colonne: `month`, `new_customers` (i clienti il cui `joined_on` cade in quel mese, 0 se nessuno) e `total_customers` (tutti i clienti iscritti fino alla fine di quel mese). Ordina per mese.

## Objective
Generare un calendario con una CTE ricorsiva e riempire i buchi.

## Explanation
La CTE ricorsiva produce dodici date di inizio mese; il `LEFT JOIN` mantiene ogni mese anche senza iscrizioni, e `COALESCE` trasforma i conteggi mancanti in 0. Una `SUM` progressiva sul calendario dà il numero cumulativo di clienti.

## Hints
1. Ancora `SELECT '2025-01-01'`, passo ricorsivo `date(first_day, '+1 month')` finché `first_day < '2025-12-01'`.
2. Collega con `LEFT JOIN` i conteggi mensili delle iscrizioni su `strftime('%Y-%m', first_day)`.
3. `COALESCE(n, 0)` per i mesi vuoti e `SUM(...) OVER (ORDER BY first_day)` per il totale.

## Test names
- Dodici mesi
