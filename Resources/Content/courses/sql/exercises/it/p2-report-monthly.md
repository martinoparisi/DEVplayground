---
id: sql-proj-report-2
title: "Report di vendita 2/3: andamento mensile"
---
## Description
Costruisci l'andamento mensile dell'incasso (solo ordini non annullati). Restituisci una riga per mese (`YYYY-MM`) con:

- `month`;
- `revenue` di quel mese;
- `running_total`: incasso cumulativo fino a quel mese incluso;
- `change`: incasso meno quello del mese precedente (`NULL` per il primo mese).

Arrotonda le tre colonne di importi a 2 decimali, ordina per mese. Usa una CTE per i totali mensili e le funzioni finestra (`SUM … OVER`, `LAG`) per il resto.

## Objective
Calcolare le tendenze con una CTE e le funzioni finestra.

## Explanation
La CTE aggrega una volta per mese; le funzioni finestra guardano poi attraverso quelle righe mensili senza comprimerle: `SUM(...) OVER (ORDER BY month)` accumula e `LAG` legge la riga precedente.

## Hints
1. `substr(ordered_on, 1, 7)` estrae `YYYY-MM`.
2. Aggrega per mese in un `WITH monthly AS (...)`.
3. `SUM(revenue) OVER (ORDER BY month)` e `revenue - LAG(revenue) OVER (ORDER BY month)`.

## Test names
- Andamento mensile
