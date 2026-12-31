---
id: sql2-ex-cohorts
title: Tempo al primo ordine
---
## Description
Per ogni cliente che ha fatto almeno un ordine, restituisci `name`, `cohort` (il mese di iscrizione, `YYYY-MM`), `days_to_first_order` (giorni interi tra `joined_on` e il primo ordine) e `orders` (quanti ordini ha fatto). Tieni solo i clienti il cui primo ordine è arrivato **entro 60 giorni** dall'iscrizione. Ordina per `days_to_first_order`, poi per nome.

## Objective
Calcolare intervalli e raggruppare per periodo con le funzioni sulle date.

## Explanation
`MIN(o.ordered_on)` è il primo ordine perché le date ISO si ordinano cronologicamente. Sottrarre due valori `julianday` dà i giorni, e `CAST(... AS INTEGER)` li rende interi. Il filtro dei 60 giorni riguarda un'aggregazione, quindi va in `HAVING`, che in SQLite può usare l'alias della colonna.

## Hints
1. `GROUP BY c.id` con `MIN(o.ordered_on)` come primo ordine.
2. `julianday(MIN(o.ordered_on)) - julianday(c.joined_on)`, convertito in `INTEGER`.
3. Filtra i valori aggregati con `HAVING`, non con `WHERE`.

## Test names
- Partenze veloci
