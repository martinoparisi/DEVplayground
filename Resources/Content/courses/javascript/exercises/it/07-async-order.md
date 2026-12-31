---
id: js-ex-async-order
title: Caricare in parallelo
---
## Description
`fetchUser(id)` simula una richiesta lenta (si risolve dopo 100 ms, oppure viene rifiutata per id minori di 1). Scrivi una funzione **async** `loadAll(ids)` che:

- carichi tutti gli utenti **in parallelo** (l'intera chiamata deve durare ben meno di `100 ms × ids.length`),
- restituisca i loro nomi nello stesso ordine di `ids`,
- se una richiesta fallisce, restituisca la stringa `failed: <message>` invece di sollevare un errore.

## Objective
Usare `async`/`await`, `Promise.all` e `try`/`catch`.

## Explanation
`ids.map(fetchUser)` avvia subito tutte le richieste; `Promise.all` le aspetta tutte e mantiene l'ordine. Se una viene rifiutata, `Promise.all` viene rifiutata e l'`await` salta nel `catch`.

## Hints
1. Crea prima tutte le promise con `ids.map(...)`, senza aspettarle una per una.
2. `await Promise.all(promises)` dà un array di risultati in ordine.
3. Racchiudi l'`await` in `try`/`catch` e restituisci `` `failed: ${error.message}` `` dal blocco catch.

## Test names
- Nomi in ordine, in parallelo
- Fallimento
