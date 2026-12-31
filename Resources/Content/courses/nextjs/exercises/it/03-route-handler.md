---
id: next-ex-route-handler
title: Un Route Handler
---
## Description
Scrivi i due export di `app/api/products/route.js` usando `Request`/`Response` standard Web:

- `GET(request)`: restituisce i prodotti come JSON. Supporta `?q=` (ricerca per nome senza distinzione tra maiuscole e minuscole) e `?max=` (prezzo massimo). Un `max` non valido (non un numero) restituisce lo stato 400 con `{"error": "max must be a number"}`.
- `POST(request)`: accetta `{"name": string, "price": number}`; aggiunge il prodotto con l'id successivo e lo restituisce con lo stato 201. I corpi non validi restituiscono 400 con `{"error": "invalid product"}`.

## Objective
Leggere parametri di query e corpi JSON, e restituire i codici di stato corretti.

## Explanation
`new URL(request.url).searchParams` legge la query string. `request.json()` viene rifiutata per un JSON malformato, quindi `.catch(() => null)` la trasforma in un fallimento di validazione. `Response.json(data, { status })` imposta corpo JSON, content type e stato in una sola chiamata.

## Hints
1. `const { searchParams } = new URL(request.url);`
2. Converti `max` con `Number` e controlla `Number.isNaN`.
3. Nel POST, valida i tipi prima di aggiungere; restituisci lo stato 201 per le risorse create.

## Test names
- GET con filtri
- Validazione del POST
