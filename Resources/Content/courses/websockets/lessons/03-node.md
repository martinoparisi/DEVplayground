## Messages need a protocol

A WebSocket only moves strings or bytes; *what they mean* is up to you. Most apps send JSON with a `type` field and keep a small, documented set of message kinds:

```json norun
{ "type": "chat", "room": "general", "user": "ada", "text": "hi!" }
{ "type": "typing", "room": "general", "user": "ada" }
{ "type": "ack", "id": 42 }
{ "type": "error", "id": 42, "message": "room not found" }
```

Validate every incoming message (it's untrusted input), ignore unknown types gracefully, and version the protocol when it changes.

## WebSocket in Node.js

Node.js 22+ includes the same `WebSocket` client as browsers. This script connects to the practice server, sends typed messages and handles them by type (remember: the server broadcasts every message to all clients, including the sender):

```javascript
const socket = new WebSocket(process.env.PRACTICE_WS);
const handlers = {
  chat: m => console.log(`[chat] ${m.user}: ${m.text}`),
  typing: m => console.log(`[typing] ${m.user}…`),
};
let received = 0;

socket.addEventListener("open", () => {
  socket.send(JSON.stringify({ type: "typing", user: "ada" }));
  socket.send(JSON.stringify({ type: "chat", user: "ada", text: "Hello from Node!" }));
  socket.send("not json at all");
});

socket.addEventListener("message", event => {
  let message;
  try { message = JSON.parse(event.data); } catch { console.log("[ignored] non-JSON message"); return check(); }
  (handlers[message.type] ?? (() => console.log(`[ignored] type ${message.type}`)))(message);
  check();
});

function check() {
  if (++received === 4) socket.close(1000, "done");     // joined + our 3 messages
}
socket.addEventListener("close", event => console.log("closed with", event.code));
```

## Request/response over WebSockets

Sometimes a client sends a command and needs *its* answer. Give each request an `id`, keep a map of pending promises, and resolve the one whose id comes back — with a timeout so nothing waits forever. Libraries such as Socket.IO (acknowledgements) and JSON-RPC follow this pattern; you'll implement it in the exercise. (To simulate a slow server, add `"delayMs": 500` to a JSON message: the practice server waits that long before broadcasting it.)

```quiz id=ws-node-q1 type=single skill=ws-node
? Why validate incoming WebSocket messages on the server?
+ They come from clients and may be malformed or malicious
- WebSocket frames are often corrupted by the network
- Browsers send binary by default
- JSON.parse is slow
> Every message is untrusted input, exactly like an HTTP request body.
```

```quiz id=ws-node-q2 type=single skill=ws-node
? How can a client match a response to the request that caused it?
+ Include an id in the request and have the response echo it
- Rely on messages arriving in the order they were sent
- Open a new WebSocket for every request
- Use the frame's opcode
> Correlation ids let many requests be in flight at once.
```

```exercise
ws-ex-request-response
```

> [!SUMMARY]
> - Define a message protocol: JSON objects with a `type` (and ids where needed).
> - Node.js has a browser-compatible `WebSocket` client.
> - Correlate requests and responses with ids, pending promises and timeouts.
