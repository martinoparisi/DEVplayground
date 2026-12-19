---
id: node-ex-router
title: Una piccola API JSON
---
## Description
Scrivi il gestore delle richieste `async function handler(req, res)` per un'API di note tenute in memoria:

- `GET /notes` → 200, array JSON delle note;
- `POST /notes` con JSON `{"text": "…"}` → 201 e la nuova nota `{"id": 1, "text": "…"}` (gli id partono da 1); un `text` mancante o vuoto → 422 `{"error": "text is required"}`;
- `GET /notes/:id` → 200 e la nota, oppure 404 `{"error": "not found"}`;
- qualsiasi altra cosa → 404 `{"error": "not found"}`.

Ogni risposta ha `Content-Type: application/json`. I test avviano un server HTTP su un socket Unix con il tuo gestore e inviano richieste.

## Objective
Instradare le richieste per metodo e percorso, analizzare corpi JSON e impostare i codici di stato.

## Explanation
`new URL(req.url, base)` separa il percorso dalla query string. Un'espressione regolare estrae l'id. Il JSON non valido viene trattato come un campo mancante, così il client riceve un 422 chiaro invece di un crash.

## Hints
1. Un piccolo helper `send(res, status, data)` mantiene coerente ogni risposta.
2. Leggi il corpo con `for await (const chunk of req)`, poi `JSON.parse` dentro un try/catch.
3. Riconosci `/notes/:id` con `/^\/notes\/(\d+)$/`.

## Test names
- Creare e leggere note
- Errori
