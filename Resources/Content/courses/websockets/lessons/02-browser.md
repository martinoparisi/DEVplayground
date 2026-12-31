## Opening a connection

The browser API is small: create a `WebSocket` with a URL, listen for events, call `send` and `close`.

```html
<h3>Echo</h3>
<form id="f"><input id="msg" value="Hello, server!"> <button>Send</button></form>
<p>State: <b id="state">connecting…</b></p>
<ol id="log"></ol>
<script>
  // PRACTICE_WS points to Dev Playground's local WebSocket server.
  const socket = new WebSocket(PRACTICE_WS);
  const states = ["connecting", "open", "closing", "closed"];
  const show = () => (document.getElementById("state").textContent = states[socket.readyState]);
  const log = text => { const li = document.createElement("li"); li.textContent = text; document.getElementById("log").append(li); };

  socket.addEventListener("open", () => { show(); log("connected"); });
  socket.addEventListener("message", event => log("← " + event.data));
  socket.addEventListener("close", event => { show(); log(`closed (${event.code})`); });
  socket.addEventListener("error", () => log("connection error"));

  document.getElementById("f").addEventListener("submit", event => {
    event.preventDefault();
    if (socket.readyState === WebSocket.OPEN) socket.send(document.getElementById("msg").value);
  });
</script>
```

The practice server sends every message to **every** connected client — with one client it behaves like an echo server; open the example twice (or use the API playground's WebSocket mode) and it becomes a chat room. Send `/time` or `/clients` for server replies.

## The essentials

- `socket.readyState`: `CONNECTING` (0), `OPEN` (1), `CLOSING` (2), `CLOSED` (3). Sending before `open` throws.
- `send(data)` accepts strings, `Blob`s and `ArrayBuffer`s; text is the common case, usually JSON.
- `close(code, reason)`: code `1000` is a normal closure; the `close` event reports the code (`1006` = connection lost without a close frame).
- There's no built-in reconnection, no acknowledgement and no request/response matching — you build those on top (lessons 3 and 4).

> [!TIP] Server-Sent Events
> If only the server needs to push (notifications, live scores), `EventSource` (Server-Sent Events) is simpler: plain HTTP, automatic reconnection, text only.

```quiz id=ws-browser-q1 type=single skill=ws-browser
? What happens if you call `socket.send()` while `readyState` is CONNECTING?
+ It throws an error (InvalidStateError)
- The message is queued automatically
- The message is sent over HTTP instead
- Nothing happens and no error is raised
> Wait for the open event (or check readyState) before sending.
```

```quiz id=ws-browser-q2 type=single skill=ws-browser
? A close event reports code 1006. What does it suggest?
+ The connection dropped abnormally (no close frame), e.g. network loss
- A normal, intentional close
- The server rejected the message format
- The message was too large
> 1006 is reserved for abnormal closures detected by the client.
```

```exercise
ws-ex-chat-client
```

> [!SUMMARY]
> - `new WebSocket(url)`, then `open`, `message`, `close`, `error` events; `send` and `close` methods.
> - Check `readyState` before sending; inspect close codes.
> - Reconnection and acknowledgements are up to you; SSE suits server-only push.
