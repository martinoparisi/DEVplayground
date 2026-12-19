## An HTTP server from scratch

`node:http` creates servers with a single **request handler**: a function receiving the request (`req`: method, url, headers, body stream) and the response (`res`: status, headers, body). Frameworks like Express add routing on top, but the core is just this:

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

On a real machine you would call `listen(3000)` and open `http://localhost:3000`. The handler code is identical.

## Calling APIs with fetch

Node has the browser's `fetch` built in. Dev Playground runs a local **practice API**; its address is in `process.env.PRACTICE_API` (sandboxed programs may reach only that server):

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

`fetch` only rejects on network failures; HTTP errors such as 404 resolve normally with `ok === false` — always check `response.ok` or `response.status`.

```quiz id=node-http-q1 type=single skill=node-http
? `await fetch(url)` returns a response with status 500. What happens?
+ The promise resolves; `response.ok` is false
- The promise rejects with an Error
- Node retries automatically
> Only network-level failures reject; check `ok` for HTTP errors.
```

```quiz id=node-http-q2 type=multiple skill=node-http
? Which are true about the request handler `(req, res) => …`?
+ The request body arrives as a stream you have to read
+ You must call `res.end()` to finish the response
- `req.url` includes the protocol and host
+ Status and headers can be set together with `res.writeHead`
> `req.url` is only the path and query, e.g. `/todos?done=true`.
```

```exercise
node-ex-router
```

> [!SUMMARY]
> - A Node HTTP server is one handler `(req, res)`; parse the URL, route by method and path, reply with JSON.
> - Read request bodies by iterating the stream; always end the response.
> - `fetch` is built in; check `response.ok` because HTTP errors don't reject.
