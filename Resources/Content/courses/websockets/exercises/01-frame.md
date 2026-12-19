---
id: ws-ex-frame
title: Encode WebSocket frames
kind: write
difficulty: intermediate
runtime: node
lesson: ws-protocol
skills: ws-protocol
---
## Description
Write `encodeText(text)` returning a `Buffer` with an **unmasked** server→client text frame:

- byte 0: `0x81` (FIN + text opcode);
- payload length `n` (in bytes, UTF-8): if `n ≤ 125` byte 1 is `n`; if `n ≤ 65535` byte 1 is `126` followed by `n` as a 2-byte big-endian integer; otherwise `127` followed by an 8-byte big-endian integer;
- then the payload.

Also write `acceptKey(key)` computing `Sec-WebSocket-Accept` (SHA-1 of key + `258EAFA5-E914-47DA-95CA-C5AB0DC85B11`, base64).

## Objective
Understand the byte-level layout of WebSocket frames and the handshake.

## Starter
```javascript
function encodeText(text) {
  return Buffer.from(text);
}

function acceptKey(key) {
  return key;
}
```

## Solution
```javascript
import { createHash } from "node:crypto";

function encodeText(text) {
  const payload = Buffer.from(text, "utf8");
  const n = payload.length;
  let header;
  if (n <= 125) {
    header = Buffer.from([0x81, n]);
  } else if (n <= 0xffff) {
    header = Buffer.alloc(4);
    header[0] = 0x81; header[1] = 126;
    header.writeUInt16BE(n, 2);
  } else {
    header = Buffer.alloc(10);
    header[0] = 0x81; header[1] = 127;
    header.writeBigUInt64BE(BigInt(n), 2);
  }
  return Buffer.concat([header, payload]);
}

function acceptKey(key) {
  return createHash("sha1").update(key + "258EAFA5-E914-47DA-95CA-C5AB0DC85B11").digest("base64");
}
```

## Explanation
The length field has three encodings so small messages cost only two header bytes. Lengths count UTF-8 **bytes**, not characters — an emoji takes four.

## Hints
1. Measure with `Buffer.from(text, "utf8").length`.
2. Use `writeUInt16BE` / `writeBigUInt64BE` for the extended lengths.
3. `createHash("sha1").update(...).digest("base64")` for the accept key.

## Tests
```test name="Small frames and handshake"
@@append
console.log(encodeText("Hi").toString("hex"));
console.log(encodeText("é😀").toString("hex"));
console.log(acceptKey("dGhlIHNhbXBsZSBub25jZQ=="));
@@expect
81024869
8106c3a9f09f9880
s3pPLMBiTxaQ9kYGzzhZRbK+xOo=
```
```test name="Extended lengths"
@@append
console.log(encodeText("a".repeat(300)).subarray(0, 4).toString("hex"), encodeText("a".repeat(300)).length);
console.log(encodeText("b".repeat(70000)).subarray(0, 10).toString("hex"));
@@expect
817e012c 304
817f0000000000011170
```
