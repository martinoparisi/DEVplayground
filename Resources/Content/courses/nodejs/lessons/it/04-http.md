## Un server HTTP da zero

`node:http` crea server con un unico **gestore delle richieste**: una funzione che riceve la richiesta (`req`: metodo, url, header, stream del corpo) e la risposta (`res`: stato, header, corpo). Framework come Express aggiungono il routing sopra, ma il nucleo è solo questo:

```js
import http from "node:http";
import path from "node:path";

const todos = [{ id: 1, title: "Learn Node", done: false }];

async function readJson(req) {
  let body = "";
  for await (const chunk of req) body += chunk;
  return body ? JSON.parse(body) : {};
}

function send(res, status, data) {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(data));
}

async function handler(req, res) {
  const url = new URL(req.url, "http://localhost");
  if (req.method === "GET" && url.pathname === "/todos") return send(res, 200, todos);
  if (req.method === "POST" && url.pathname === "/todos") {
    const input = await readJson(req);
    if (!input.title) return send(res, 422, { error: "title is required" });
    const todo = { id: todos.length + 1, title: input.title, done: false };
    todos.push(todo);
    return send(res, 201, todo);
  }
  send(res, 404, { error: `no route for ${req.method} ${url.pathname}` });
}

// The sandbox blocks TCP ports, so the server listens on a Unix socket in the working folder.
const socketPath = path.join(process.cwd(), "api.sock");
const server = http.createServer(handler).listen(socketPath, async () => {
  const request = (method, p, body) => new Promise(resolve => {
    const req = http.request({ socketPath, path: p, method, headers: { "Content-Type": "application/json" } }, res => {
      let data = "";
      res.on("data", c => (data += c));
      res.on("end", () => resolve(`${res.statusCode} ${data}`));
    });
    req.end(body ? JSON.stringify(body) : undefined);
  });
  console.log(await request("POST", "/todos", { title: "Write tests" }));
  console.log(await request("POST", "/todos", {}));
  console.log(await request("GET", "/todos"));
  console.log(await request("DELETE", "/nope"));
  server.close();
});
```

Su una macchina reale chiameresti `listen(3000)` e apriresti `http://localhost:3000`. Il codice del gestore è identico.

## Chiamare API con fetch

Node ha integrato il `fetch` del browser. Dev Playground esegue una **API di pratica** locale; il suo indirizzo è in `process.env.PRACTICE_API` (i programmi in sandbox possono raggiungere solo quel server):

```js
const base = process.env.PRACTICE_API;

const response = await fetch(`${base}/todos?userId=2`);
if (!response.ok) throw new Error(`HTTP ${response.status}`);
const todos = await response.json();
console.log(`${todos.length} todos, ${todos.filter(t => t.completed).length} done`);

const created = await fetch(`${base}/todos`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ title: "Call an API from Node", userId: 2 }),
});
console.log(created.status, (await created.json()).title);

const missing = await fetch(`${base}/todos/999`);
console.log(missing.status, missing.ok);
```

`fetch` viene rifiutata solo per i guasti di rete; gli errori HTTP come 404 si risolvono normalmente con `ok === false` — controlla sempre `response.ok` o `response.status`.

```quiz id=node-http-q1 type=single skill=node-http
? `await fetch(url)` restituisce una risposta con stato 500. Che cosa succede?
+ La promise si risolve; `response.ok` è false
- La promise viene rifiutata con un Error
- Node riprova automaticamente
> Solo i guasti a livello di rete provocano un rifiuto; controlla `ok` per gli errori HTTP.
```

```quiz id=node-http-q2 type=multiple skill=node-http
? Quali affermazioni sul gestore delle richieste `(req, res) => …` sono vere?
+ Il corpo della richiesta arriva come uno stream che devi leggere
+ Devi chiamare `res.end()` per terminare la risposta
- `req.url` include il protocollo e l'host
+ Stato e header si possono impostare insieme con `res.writeHead`
> `req.url` è solo il percorso con la query, per esempio `/todos?done=true`.
```

```exercise
node-ex-router
```

> [!SUMMARY]
> - Un server HTTP di Node è un unico gestore `(req, res)`; analizza l'URL, instrada per metodo e percorso, rispondi con JSON.
> - Leggi il corpo delle richieste scorrendo lo stream; termina sempre la risposta.
> - `fetch` è integrato; controlla `response.ok` perché gli errori HTTP non provocano un rifiuto.
