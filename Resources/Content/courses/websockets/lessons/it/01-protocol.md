## Oltre richiesta/risposta

HTTP funziona a richiesta/risposta: il client chiede, il server risponde. Per chat, dashboard in tempo reale, giochi multigiocatore o modifica collaborativa, è il **server** a dover inviare i dati ogni volta che succede qualcosa. Il polling («c'è qualcosa di nuovo?» ogni secondo) spreca richieste e aggiunge latenza. Un **WebSocket** è un'unica connessione TCP di lunga durata su cui entrambe le parti possono inviare messaggi in qualsiasi momento.

## L'handshake

Un WebSocket inizia come una normale richiesta HTTP che chiede di **aggiornare** (upgrade) la connessione:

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

Il server dimostra di aver capito il protocollo WebSocket calcolando l'hash della chiave del client con un GUID fisso:

```javascript
import { createHash } from "node:crypto";

const GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";
const key = "dGhlIHNhbXBsZSBub25jZQ==";
const accept = createHash("sha1").update(key + GUID).digest("base64");
console.log(accept);
```

Dopo la risposta `101`, HTTP è finito e la stessa connessione trasporta i **frame** WebSocket.

## Frame

Ogni messaggio viene inviato come uno o più frame. I primi due byte contengono l'essenziale:

| Bit | Significato |
|------|---------|
| FIN | ultimo frame del messaggio |
| opcode (4 bit) | `0x1` testo, `0x2` binario, `0x8` chiusura, `0x9` ping, `0xA` pong |
| MASK | impostato sui frame dal client al server (payload in XOR con una chiave di 4 byte) |
| lunghezza del payload | 0–125 direttamente; 126 → i 2 byte successivi; 127 → gli 8 byte successivi |

```javascript
// A server → client text frame for "Hi" (unmasked): FIN+text, length 2, then the bytes.
const payload = Buffer.from("Hi");
const frame = Buffer.concat([Buffer.from([0x80 | 0x1, payload.length]), payload]);
console.log(frame.toString("hex"));
```

`ws://` è in chiaro, `wss://` è cifrato con TLS (in produzione usa sempre `wss://`).

```quiz id=ws-proto-q1 type=single skill=ws-protocol
? Quale codice di stato completa un handshake WebSocket riuscito?
+ 101 Switching Protocols
- 200 OK
- 201 Created
- 204 No Content
> La connessione passa da HTTP al protocollo WebSocket.
```

```quiz id=ws-proto-q2 type=truefalse skill=ws-protocol
? Dopo l'handshake, ciascuna parte può inviare un messaggio in qualsiasi momento senza aspettare una richiesta.
= true
> È proprio lo scopo: comunicazione full-duplex su un'unica connessione.
```

```exercise
ws-ex-frame
```

> [!SUMMARY]
> - I WebSocket danno un canale persistente e full-duplex per l'invio dal server.
> - Iniziano con un Upgrade HTTP; il server risponde 101 con Sec-WebSocket-Accept.
> - I messaggi viaggiano in frame con degli opcode (testo, binario, chiusura, ping/pong).
