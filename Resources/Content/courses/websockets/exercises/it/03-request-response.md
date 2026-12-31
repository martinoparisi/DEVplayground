---
id: ws-ex-request-response
title: Richiesta/risposta su un socket
---
## Description
Scrivi `createClient(url)` che restituisca una promise per `{ request(payload, timeoutMs = 1000), close() }`:

- `request` invia `{ "id": <n>, ...payload }` (id 1, 2, 3, …) e restituisce una promise che si risolve con il primo messaggio in arrivo (JSON) che porta lo stesso `id`;
- se nessun messaggio corrispondente arriva entro `timeoutMs`, rifiuta con `Error("timeout <id>")`;
- i messaggi non JSON e quelli senza un id in attesa vengono ignorati.

Il server di pratica ritrasmette ogni messaggio, quindi ogni richiesta riceve il proprio eco — e un messaggio che contiene `"delayMs": N` viene trattenuto N millisecondi, il che ti permette di testare i timeout.

## Objective
Abbinare messaggi asincroni alle richieste in attesa.

## Explanation
Una `Map` da id a promise in attesa permette di avere molte richieste in corso; il gestore dei messaggi risolve esattamente quella corrispondente. I timeout ripuliscono la loro voce così le risposte tardive vengono ignorate invece di risolvere promise superate.

## Hints
1. Aspetta l'evento `open` prima di restituire il client.
2. Tieni `pending = new Map()` di id → `{ resolve, timer }` e risolvilo nel gestore dei messaggi.
3. Usa `setTimeout` per rifiutare e cancellare la voce dopo `timeoutMs`.

## Test names
- Richieste concorrenti
- Timeout
