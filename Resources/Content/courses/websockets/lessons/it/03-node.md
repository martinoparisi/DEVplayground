## I messaggi hanno bisogno di un protocollo

Un WebSocket sposta solo stringhe o byte; *che cosa significano* lo decidi tu. La maggior parte delle app invia JSON con un campo `type` e mantiene un piccolo insieme documentato di tipi di messaggio:

```json norun
{ "type": "chat", "room": "general", "user": "ada", "text": "hi!" }
{ "type": "typing", "room": "general", "user": "ada" }
{ "type": "ack", "id": 42 }
{ "type": "error", "id": 42, "message": "room not found" }
```

Valida ogni messaggio in arrivo (è input non fidato), ignora con eleganza i tipi sconosciuti e versiona il protocollo quando cambia.

## WebSocket in Node.js

Node.js 22+ include lo stesso client `WebSocket` dei browser. Questo script si collega al server di pratica, invia messaggi tipizzati e li gestisce per tipo (ricorda: il server ritrasmette ogni messaggio a tutti i client, compreso il mittente):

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

## Richiesta/risposta sui WebSocket

A volte un client invia un comando e ha bisogno della *sua* risposta. Dai a ogni richiesta un `id`, tieni una map delle promise in attesa, e risolvi quella il cui id torna indietro — con un timeout così niente aspetta per sempre. Librerie come Socket.IO (acknowledgement) e JSON-RPC seguono questo schema; lo implementerai nell'esercizio. (Per simulare un server lento, aggiungi `"delayMs": 500` a un messaggio JSON: il server di pratica aspetta tanto prima di ritrasmetterlo.)

```quiz id=ws-node-q1 type=single skill=ws-node
? Perché validare sul server i messaggi WebSocket in arrivo?
+ Arrivano dai client e possono essere malformati o malevoli
- I frame WebSocket vengono spesso corrotti dalla rete
- I browser inviano dati binari per default
- JSON.parse è lento
> Ogni messaggio è input non fidato, esattamente come il corpo di una richiesta HTTP.
```

```quiz id=ws-node-q2 type=single skill=ws-node
? Come può un client abbinare una risposta alla richiesta che l'ha provocata?
+ Includendo un id nella richiesta e facendolo ripetere nella risposta
- Contando sul fatto che i messaggi arrivino nell'ordine in cui sono stati inviati
- Aprendo un nuovo WebSocket per ogni richiesta
- Usando l'opcode del frame
> Gli id di correlazione permettono di avere molte richieste in corso contemporaneamente.
```

```exercise
ws-ex-request-response
```

> [!SUMMARY]
> - Definisci un protocollo dei messaggi: oggetti JSON con un `type` (e id dove servono).
> - Node.js ha un client `WebSocket` compatibile con il browser.
> - Abbina richieste e risposte con id, promise in attesa e timeout.
