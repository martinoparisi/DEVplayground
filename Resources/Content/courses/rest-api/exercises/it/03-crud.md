---
id: rest-ex-crud
title: CRUD da Python
---
## Description
Usando solo la libreria standard (`urllib.request`, `json`, `os`), scrivi `call(method, path, body=None)` che restituisca `(status, data)` — anche per gli stati d'errore (cattura `urllib.error.HTTPError`, il cui corpo contiene l'errore JSON; `data` è `None` per il 204). Poi esegui, stampando `status` e un breve valore per ciascuna:

1. `POST /todos` con `{"title": "Write docs", "userId": 2}` → stampa lo stato e il nuovo id;
2. `PATCH` di quel todo con `{"completed": true}` → stampa lo stato e `completed`;
3. `POST /todos` con `{"title": ""}` → stampa lo stato e l'errore;
4. `DELETE` del todo → stampa lo stato;
5. di nuovo `GET` → stampa lo stato.

## Objective
Inviare ogni metodo e gestire sia le risposte di successo sia quelle d'errore.

## Explanation
`urllib` solleva `HTTPError` per i 4xx/5xx; il suo `code` e il corpo restano disponibili, quindi l'helper li restituisce come per qualsiasi altra risposta. La sequenza mostra il ciclo di vita di una risorsa: creata (201), modificata (200), cancellata (204), poi sparita (404).

## Hints
1. Costruisci una `urllib.request.Request` con `data`, `method` e un content type JSON.
2. Cattura `urllib.error.HTTPError` e leggi `error.code` ed `error.read()`.
3. Le risposte 204 hanno un corpo vuoto: restituisci `None`.

## Test names
- Ciclo di vita
