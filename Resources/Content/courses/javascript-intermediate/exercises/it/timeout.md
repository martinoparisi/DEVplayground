---
id: js2-ex-timeout
title: sleep e withTimeout
---
## Description
Scrivi:

- `sleep(ms)` → una promise che si risolve dopo `ms` millisecondi;
- `class TimeoutError extends Error` con `name` `"TimeoutError"`;
- `withTimeout(promise, ms)` → si risolve o viene rifiutata come `promise` se questa si conclude entro `ms`, altrimenti viene rifiutata con `new TimeoutError("timed out after <ms> ms")`. Quando vince la promise, il timer va **cancellato** così non tiene in esecuzione il programma.

## Objective
Avvolgere i timer nelle promise e mettere in gara i compiti contro una scadenza.

## Explanation
`Promise.race` si conclude con la prima promise che si conclude: il lavoro vero o la scadenza che rifiuta. `finally` viene eseguito in entrambi i casi e cancella il timer — altrimenti un timeout in sospeso tiene in vita l'event loop di Node (e il tuo programma) finché non scatta.

## Hints
1. `new Promise(resolve => setTimeout(resolve, ms))`.
2. Crea una promise di scadenza che viene rifiutata con un `TimeoutError` dentro un `setTimeout`, conservando l'id del timer.
3. `Promise.race([promise, deadline]).finally(() => clearTimeout(timer))`.

## Test names
- Si risolve, va in timeout
- Gli errori passano
- Il timer viene cancellato
