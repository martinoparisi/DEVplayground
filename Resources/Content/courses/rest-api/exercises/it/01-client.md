---
id: rest-ex-client
title: Un client di riepilogo dei todo
---
## Description
Usando `fetch` e `process.env.PRACTICE_API`, stampa un riepilogo per gli utenti da 1 a 3, una riga ciascuno:

```text
Ada Lovelace: 3 todos, 1 done
```

Scarica l'utente da `/users/{id}` e i suoi todo da `/users/{id}/todos`. Controlla `response.ok` e lancia un `Error` con lo stato se una richiesta fallisce.

## Objective
Fare richieste GET, controllare gli stati e combinare risposte JSON.

## Explanation
Un piccolo helper centralizza la gestione degli errori. `Promise.all` scarica in modo concorrente l'utente e i suoi todo; il riepilogo viene calcolato dagli array JSON.

## Hints
1. Scrivi `getJSON(path)` che controlli `response.ok`.
2. Scarica `/users/${id}` e `/users/${id}/todos`.
3. Conta i todo `completed` con `filter`.

## Test names
- Riepilogo
