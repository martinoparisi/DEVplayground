---
id: pg-ex-jsonb
title: Interrogare documenti JSONB
---
## Description
Il codice di partenza crea una tabella `devices` con una colonna JSONB `specs`. Scrivi una query che restituisca `name`, `vendor` (testo preso da `specs`) e `battery_hours` (il `battery.hours` annidato come intero) per i dispositivi **wireless** che hanno una batteria, ordinati per `battery_hours` decrescente.

Mantieni le istruzioni `CREATE TABLE` e `INSERT` in cima allo script.

## Objective
Usare `@>`, `?`, `->>` e `#>>` con le conversioni.

## Explanation
`@>` tiene i dispositivi wireless, `? 'battery'` richiede la chiave, `->>` estrae testo e `#>>` segue un percorso; la conversione rende le ore ordinabili come numeri.

## Hints
1. Filtra con `specs @> '{"wireless": true}'` e `specs ? 'battery'`.
2. `specs ->> 'vendor'` per il produttore.
3. `(specs #>> '{battery,hours}')::int` per le ore.

## Test names
- Dispositivi wireless con batteria
