## Richiesta, risposta

Le API web si basano su **HTTP**. Un client invia una **richiesta** — un metodo, un URL, degli header e un corpo facoltativo — e il server risponde con una **risposta** — un codice di stato, degli header e un corpo facoltativo (di solito JSON).

```text norun
POST /todos HTTP/1.1
Host: api.example.com
Content-Type: application/json
Authorization: Bearer eyJhbGciOi…

{"title": "Learn HTTP", "userId": 1}

HTTP/1.1 201 Created
Content-Type: application/json
Location: /todos/16

{"id": 16, "title": "Learn HTTP", "userId": 1, "completed": false}
```

**REST** è uno stile per progettare queste API attorno a delle **risorse** (todo, utenti) identificate da URL e manipolate con metodi standard.

## Metodi

| Metodo | Significato | Corpo |
|--------|---------|------|
| `GET` | leggere una risorsa o una collezione | no |
| `POST` | creare una risorsa in una collezione | sì |
| `PUT` | sostituire una risorsa | sì |
| `PATCH` | modificare una parte di una risorsa | sì |
| `DELETE` | rimuovere una risorsa | no |

## Codici di stato

| Classe | Significato | Codici comuni |
|-------|---------|--------------|
| 2xx | successo | 200 OK, 201 Created, 204 No Content |
| 3xx | reindirizzamento | 301, 304 Not Modified |
| 4xx | errore del client | 400 Bad Request, 401, 403, 404 Not Found, 409 Conflict, 422 Unprocessable |
| 5xx | errore del server | 500, 502, 503 |

## Parlare con l'API di pratica

Dev Playground esegue un'API di pratica locale (il suo indirizzo è in `PRACTICE_API`; il tuo codice può raggiungere solo quel server). Prova le stesse richieste anche in **Playground › API**.

```javascript
const api = process.env.PRACTICE_API;

const list = await fetch(`${api}/todos?userId=1`);
console.log("GET /todos?userId=1 →", list.status, list.headers.get("content-type"));
const todos = await list.json();
console.log(todos.length, "todos:", todos.map(t => t.title).join(" | "));

const created = await fetch(`${api}/todos`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ title: "Learn HTTP", userId: 1 }),
});
console.log("POST /todos →", created.status, "Location:", created.headers.get("location"));

const missing = await fetch(`${api}/todos/999`);
console.log("GET /todos/999 →", missing.status, (await missing.json()).error);
```

```quiz id=rest-http-q1 type=single skill=rest-http
? Una richiesta prova a leggere `/users/42`, ma quell'utente non esiste. Quale stato dovrebbe restituire il server?
+ 404 Not Found
- 200 OK con un corpo vuoto
- 500 Internal Server Error
- 201 Created
> La risorsa non esiste: un errore 4xx lato client.
```

```quiz id=rest-http-q2 type=multiple skill=rest-http
? Quali affermazioni sono vere?
+ I codici 2xx indicano successo
+ Un codice 5xx significa che il server ha fallito
- Gli errori 4xx sono colpa del server
+ Le risposte 204 non hanno corpo
> 4xx significa che era sbagliata la richiesta stessa (dati non validi, autenticazione mancante, risorsa sconosciuta).
```

```exercise
rest-ex-client
```

> [!SUMMARY]
> - Richiesta HTTP = metodo + URL + header + corpo; risposta = stato + header + corpo.
> - REST associa le operazioni CRUD a GET/POST/PUT/PATCH/DELETE sugli URL delle risorse.
> - Le classi di stato distinguono successo (2xx), errori del client (4xx) ed errori del server (5xx).
