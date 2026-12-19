---
id: ws-ex-backoff
title: Riconnettersi con il backoff
---
## Description
Scrivi `async function connectWithRetry(connect, { retries, base, max, random = Math.random, sleep })`:

- chiama `connect()` (una funzione async che si risolve con una connessione o viene rifiutata);
- in caso di fallimento, aspetta `delay(attempt)` usando la `sleep(ms)` fornita e riprova, fino a `retries` nuovi tentativi (quindi al massimo `retries + 1` tentativi);
- `delay(attempt)` = jitter uguale: `exp = min(max, base * 2 ** attempt)`, ritardo = `round(exp / 2 + random() * exp / 2)`, con `attempt` che parte da 0;
- risolvi con la connessione, oppure rifiuta con `Error("gave up after N attempts")`.

## Objective
Implementare il backoff esponenziale con jitter, in modo testabile (casualità e sleep iniettati).

## Explanation
Iniettare `sleep` e `random` rende deterministica nei test la logica dei tempi, mentre il codice reale passa una sleep basata su timer e `Math.random`. Il limite (`max`) tiene limitati i ritardi per quanto a lungo duri l'interruzione.

## Hints
1. Cicla sui tentativi con `try { return await connect(); }`.
2. Fermati quando `attempt >= retries` e lancia l'errore riassuntivo.
3. Calcola il ritardo esponenziale con il limite, aggiungi il jitter, `await sleep(delay)`.

## Test names
- Riesce dopo alcuni fallimenti
- Si arrende e limita i ritardi
