## Beyond request/response

HTTP is request/response: the client asks, the server answers. For chat, live dashboards, multiplayer games or collaborative editing, the **server** needs to push data whenever something happens. Polling ("anything new?" every second) wastes requests and adds latency. A **WebSocket** is a single, long-lived TCP connection on which both sides can send messages at any time.

## The handshake

A WebSocket starts as an ordinary HTTP request asking to **upgrade** the connection:

```text norun
GET /chat HTTP/1.1
Host: example.com
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==
Sec-WebSocket-Version: 13

HTTP/1.1 101 Switching Protocols
Upgrade: websocket
Connection: Upgrade
Sec-WebSocket-Accept: s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
```

The server proves it understood the WebSocket protocol by hashing the client's key with a fixed GUID:

```javascript
import { createHash } from "node:crypto";

const GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";
const key = "dGhlIHNhbXBsZSBub25jZQ==";
const accept = createHash("sha1").update(key + GUID).digest("base64");
console.log(accept);
```

After the `101` response, HTTP is over and the same connection carries WebSocket **frames**.

## Frames

Each message is sent as one or more frames. The first two bytes hold the essentials:

| Bits | Meaning |
|------|---------|
| FIN | last frame of the message |
| opcode (4 bits) | `0x1` text, `0x2` binary, `0x8` close, `0x9` ping, `0xA` pong |
| MASK | set on client→server frames (payload XORed with a 4-byte key) |
| payload length | 0–125 directly; 126 → next 2 bytes; 127 → next 8 bytes |

```javascript
// A server → client text frame for "Hi" (unmasked): FIN+text, length 2, then the bytes.
const payload = Buffer.from("Hi");
const frame = Buffer.concat([Buffer.from([0x80 | 0x1, payload.length]), payload]);
console.log(frame.toString("hex"));
```

`ws://` is plain, `wss://` is TLS-encrypted (always use `wss://` in production).

```quiz id=ws-proto-q1 type=single skill=ws-protocol
? Which status code completes a successful WebSocket handshake?
+ 101 Switching Protocols
- 200 OK
- 201 Created
- 204 No Content
> The connection switches from HTTP to the WebSocket protocol.
```

```quiz id=ws-proto-q2 type=truefalse skill=ws-protocol
? After the handshake, either side can send a message at any time without waiting for a request.
= true
> That's the point: full-duplex communication on one connection.
```

```exercise
ws-ex-frame
```

> [!SUMMARY]
> - WebSockets give a persistent, full-duplex channel for server push.
> - They start with an HTTP Upgrade; the server answers 101 with Sec-WebSocket-Accept.
> - Messages travel in frames with opcodes (text, binary, close, ping/pong).
