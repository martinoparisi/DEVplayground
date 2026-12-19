---
id: ws-ex-frame
title: Codificare frame WebSocket
---
## Description
Scrivi `encodeText(text)` che restituisca un `Buffer` con un frame di testo **non mascherato** dal server al client:

- byte 0: `0x81` (FIN + opcode di testo);
- lunghezza del payload `n` (in byte, UTF-8): se `n ≤ 125` il byte 1 vale `n`; se `n ≤ 65535` il byte 1 vale `126` seguito da `n` come intero big-endian di 2 byte; altrimenti `127` seguito da un intero big-endian di 8 byte;
- poi il payload.

Scrivi anche `acceptKey(key)` che calcoli `Sec-WebSocket-Accept` (SHA-1 di key + `258EAFA5-E914-47DA-95CA-C5AB0DC85B11`, in base64).

## Objective
Capire la struttura a livello di byte dei frame WebSocket e dell'handshake.

## Explanation
Il campo della lunghezza ha tre codifiche così i messaggi piccoli costano solo due byte di intestazione. Le lunghezze contano i **byte** UTF-8, non i caratteri — un'emoji ne occupa quattro.

## Hints
1. Misura con `Buffer.from(text, "utf8").length`.
2. Usa `writeUInt16BE` / `writeBigUInt64BE` per le lunghezze estese.
3. `createHash("sha1").update(...).digest("base64")` per la chiave di accettazione.

## Test names
- Frame piccoli e handshake
- Lunghezze estese
