---
id: js2-ex-settled
title: Caricare molte cose insieme
---
## Description
Scrivi due funzioni async:

- `loadAll(ids, fetchUser)` chiama `fetchUser(id)` per ogni id **in parallelo** e restituisce `{ users, failed }`: i nomi degli utenti caricati (nell'ordine di `ids`) e gli id la cui richiesta è fallita;
- `fastest(mirrors, ping)` chiama `ping(mirror)` per tutti i mirror insieme e restituisce il primo mirror il cui ping **riesce**, oppure `"none"` quando falliscono tutti.

## Objective
Scegliere il combinatore di promise giusto per ogni lavoro.

## Explanation
`map` avvia subito ogni richiesta; `allSettled` le aspetta tutte e mantiene l'ordine dell'input, quindi l'indice dice a quale id appartiene ogni risultato. `Promise.any` si risolve con il primo successo e viene rifiutata (con un `AggregateError`) solo quando tutti i ping sono falliti — esattamente il caso «none».

## Hints
1. `await Promise.allSettled(ids.map(id => fetchUser(id)))`, poi controlla `result.status` per ogni indice.
2. Avvolgi ogni ping in una funzione async che restituisce il nome del mirror quando il ping riesce.
3. `Promise.any` viene rifiutata solo se falliscono tutti: cattura quel caso e restituisci `"none"`.

## Test names
- Caricamento parallelo con fallimenti
- Primo mirror riuscito
