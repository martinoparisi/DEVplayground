---
id: ws-ex-request-response
title: Request/response over a socket
kind: write
difficulty: advanced
runtime: node
lesson: ws-node
skills: ws-node
---
## Description
Write `createClient(url)` returning a promise for `{ request(payload, timeoutMs = 1000), close() }`:

- `request` sends `{ "id": <n>, ...payload }` (ids 1, 2, 3, …) and returns a promise that resolves with the first incoming message (JSON) carrying the same `id`;
- if no matching message arrives within `timeoutMs`, reject with `Error("timeout <id>")`;
- non-JSON messages and messages without a pending id are ignored.

The practice server broadcasts every message back, so each request receives its own echo — and a message containing `"delayMs": N` is held back N milliseconds, which lets you test timeouts.

## Objective
Correlate asynchronous messages with pending requests.

## Starter
```javascript
async function createClient(url) {
  const socket = new WebSocket(url);
  return {
    request(payload) { socket.send(JSON.stringify(payload)); return Promise.resolve(payload); },
    close() { socket.close(); },
  };
}
```

## Solution
```javascript
async function createClient(url) {
  const socket = new WebSocket(url);
  await new Promise((resolve, reject) => {
    socket.addEventListener("open", resolve, { once: true });
    socket.addEventListener("error", () => reject(new Error("connection failed")), { once: true });
  });
  const pending = new Map();
  let nextId = 1;

  socket.addEventListener("message", event => {
    let message;
    try { message = JSON.parse(event.data); } catch { return; }
    const entry = pending.get(message?.id);
    if (!entry) return;
    pending.delete(message.id);
    clearTimeout(entry.timer);
    entry.resolve(message);
  });

  return {
    request(payload, timeoutMs = 1000) {
      const id = nextId++;
      return new Promise((resolve, reject) => {
        const timer = setTimeout(() => { pending.delete(id); reject(new Error(`timeout ${id}`)); }, timeoutMs);
        pending.set(id, { resolve, timer });
        socket.send(JSON.stringify({ id, ...payload }));
      });
    },
    close() { socket.close(); },
  };
}
```

## Explanation
A `Map` from id to pending promise lets many requests be in flight; the message handler resolves exactly the matching one. Timeouts clean up their entry so late answers are ignored instead of resolving stale promises.

## Hints
1. Await the `open` event before returning the client.
2. Keep `pending = new Map()` of id → `{ resolve, timer }` and resolve it in the message handler.
3. Use `setTimeout` to reject and delete the entry after `timeoutMs`.

## Tests
```test name="Concurrent requests"
@@append
const client = await createClient(process.env.PRACTICE_WS);
const [a, b] = await Promise.all([client.request({ op: "sum", values: [1, 2] }), client.request({ op: "echo", text: "hi" })]);
console.log(a.id, a.op, b.id, b.text);
client.close();
@@expect
1 sum 2 hi
```
```test name="Timeouts"
@@append
const client = await createClient(process.env.PRACTICE_WS);
try { await client.request({ op: "slow", delayMs: 400 }, 100); } catch (e) { console.log(e.message); }
const ok = await client.request({ op: "after" });
console.log(ok.id, ok.op);
client.close();
@@expect
timeout 1
2 after
```
