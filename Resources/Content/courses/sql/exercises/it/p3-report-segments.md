---
id: sql-proj-report-3
title: "Report di vendita 3/3: segmenti di clienti"
---
## Description
Classifica **ogni** cliente (compresi quelli senza ordini):

| Segmento | Regola (controllata in quest'ordine) |
|---------|------------------------------|
| `inactive` | nessun ordine non annullato |
| `vip` | incasso ≥ 300 |
| `at risk` | ultimo ordine non annullato prima del `2025-06-01` |
| `regular` | tutti gli altri |

Restituisci `name`, `revenue` (0 per i clienti inattivi, arrotondato a 2 decimali) e `segment`, ordinati per incasso decrescente, poi per nome.

## Objective
Combinare una CTE, un LEFT JOIN, COALESCE e CASE in un report aziendale.

## Explanation
La CTE calcola l'incasso e la data dell'ultimo ordine per cliente; il `LEFT JOIN` tiene i clienti senza ordini (le loro colonne sono `NULL`), `COALESCE` le trasforma in 0 e `CASE` applica le regole in ordine di priorità — vince il primo `WHEN` che corrisponde.

## Hints
1. Aggrega per cliente in una CTE: `SUM(...) AS revenue, MAX(ordered_on) AS last_order`.
2. `customers LEFT JOIN spend` tiene tutti.
3. Scrivi i rami del `CASE` nell'ordine della tabella.

## Test names
- Segmenti
