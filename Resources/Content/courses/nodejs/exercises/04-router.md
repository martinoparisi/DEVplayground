---
id: node-ex-router
title: A tiny JSON API
kind: write
difficulty: advanced
runtime: node
lesson: node-http
skills: node-http
---
## Description
Write the request handler `async function handler(req, res)` for a notes API kept in memory:

- `GET /notes` → 200, JSON array of notes;
- `POST /notes` with JSON `{"text": "…"}` → 201 and the new note `{"id": 1, "text": "…"}` (ids start at 1); a missing or blank `text` → 422 `{"error": "text is required"}`;
- `GET /notes/:id` → 200 and the note, or 404 `{"error": "not found"}`;
- anything else → 404 `{"error": "not found"}`.

Every response has `Content-Type: application/json`. The tests start an HTTP server on a Unix socket with your handler and send requests.

## Objective
Route requests by method and path, parse JSON bodies and set status codes.

## Starter
```javascript
import http from "node:http";

async function handler(req, res) {
  res.end("[]");
}
```

## Solution
```javascript
import http from "node:http";

const notes = [];

function send(res, status, data) {
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(JSON.stringify(data));
}

async function handler(req, res) {
  const { pathname } = new URL(req.url, "http://localhost");
  if (req.method === "GET" && pathname === "/notes") return send(res, 200, notes);
  if (req.method === "POST" && pathname === "/notes") {
    let body = "";
    for await (const chunk of req) body += chunk;
    let input = {};
    try { input = JSON.parse(body || "{}"); } catch { input = {}; }
    if (typeof input.text !== "string" || !input.text.trim()) return send(res, 422, { error: "text is required" });
    const note = { id: notes.length + 1, text: input.text.trim() };
    notes.push(note);
    return send(res, 201, note);
  }
  const match = pathname.match(/^\/notes\/(\d+)$/);
  if (req.method === "GET" && match) {
    const note = notes.find(n => n.id === Number(match[1]));
    return note ? send(res, 200, note) : send(res, 404, { error: "not found" });
  }
  send(res, 404, { error: "not found" });
}
```

## Explanation
`new URL(req.url, base)` separates the path from the query string. A regular expression extracts the id. Invalid JSON is treated like a missing field, so the client gets a clear 422 instead of a crash.

## Hints
1. A small `send(res, status, data)` helper keeps every response consistent.
2. Read the body with `for await (const chunk of req)`, then `JSON.parse` inside try/catch.
3. Match `/notes/:id` with `/^\/notes\/(\d+)$/`.

## Tests
```test name="Create and read notes"
@@append
import path from "node:path";
const socketPath = path.join(process.cwd(), "t.sock");
const call = (method, p, body) => new Promise(resolve => {
  const req = http.request({ socketPath, path: p, method, headers: { "Content-Type": "application/json" } }, res => {
    let data = ""; res.on("data", c => (data += c));
    res.on("end", () => resolve(`${res.statusCode} ${res.headers["content-type"]} ${data}`));
  });
  req.end(body);
});
const server = http.createServer(handler).listen(socketPath, async () => {
  console.log(await call("POST", "/notes", JSON.stringify({ text: " buy milk " })));
  console.log(await call("POST", "/notes", JSON.stringify({ text: "call Ada" })));
  console.log(await call("GET", "/notes/2"));
  console.log(await call("GET", "/notes"));
  server.close();
});
@@expect
201 application/json {"id":1,"text":"buy milk"}
201 application/json {"id":2,"text":"call Ada"}
200 application/json {"id":2,"text":"call Ada"}
200 application/json [{"id":1,"text":"buy milk"},{"id":2,"text":"call Ada"}]
```
```test name="Errors"
@@append
import path from "node:path";
const socketPath = path.join(process.cwd(), "t.sock");
const call = (method, p, body) => new Promise(resolve => {
  const req = http.request({ socketPath, path: p, method }, res => {
    let data = ""; res.on("data", c => (data += c));
    res.on("end", () => resolve(`${res.statusCode} ${data}`));
  });
  req.end(body);
});
const server = http.createServer(handler).listen(socketPath, async () => {
  console.log(await call("POST", "/notes", "{oops"));
  console.log(await call("POST", "/notes", JSON.stringify({ text: "   " })));
  console.log(await call("GET", "/notes/9"));
  console.log(await call("DELETE", "/notes"));
  server.close();
});
@@expect
422 {"error":"text is required"}
422 {"error":"text is required"}
404 {"error":"not found"}
404 {"error":"not found"}
```
