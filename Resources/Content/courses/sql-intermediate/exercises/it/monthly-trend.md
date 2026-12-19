---
id: sql2-ex-monthly-trend
title: Andamento mensile dell'incasso
---
## Description
Per ogni mese con ordini non annullati, restituisci `month` (`YYYY-MM`), `revenue` (arrotondato a 2 decimali), `running_total` (incasso di quel mese e di tutti i precedenti, arrotondato) e `change` rispetto al mese precedente nell'elenco (arrotondato; `NULL` per il primo mese). Ordina per mese.

## Objective
Combinare un totale progressivo e LAG in un unico report.

## Explanation
Aggregare prima per mese dà una riga per mese; le funzioni finestra lavorano poi su quelle righe. `SUM(...) OVER (ORDER BY month)` accumula e `LAG` prende l'incasso del mese precedente. L'arrotondamento avviene solo alla fine, così nel totale progressivo non si accumulano errori di arrotondamento.

## Hints
1. Una CTE con una riga per mese: `strftime('%Y-%m', ordered_on)` e l'incasso non arrotondato, senza gli ordini annullati.
2. `SUM(revenue) OVER (ORDER BY month)` è il totale progressivo.
3. `revenue - LAG(revenue) OVER (ORDER BY month)` è la variazione; arrotonda ogni colonna alla fine.

## Test names
- Andamento
