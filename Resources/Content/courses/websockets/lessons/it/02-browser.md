## Aprire una connessione

L'API del browser è piccola: crea un `WebSocket` con un URL, ascolta gli eventi, chiama `send` e `close`.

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

Il server di pratica invia ogni messaggio a **ogni** client connesso — con un solo client si comporta come un server eco; apri l'esempio due volte (o usa la modalità WebSocket del playground API) e diventa una chat. Invia `/time` o `/clients` per ricevere risposte dal server.

## L'essenziale

- `socket.readyState`: `CONNECTING` (0), `OPEN` (1), `CLOSING` (2), `CLOSED` (3). Inviare prima di `open` lancia un errore.
- `send(data)` accetta stringhe, `Blob` e `ArrayBuffer`; il testo è il caso comune, di solito JSON.
- `close(code, reason)`: il codice `1000` è una chiusura normale; l'evento `close` riporta il codice (`1006` = connessione persa senza un frame di chiusura).
- Non c'è riconnessione integrata, né conferma di ricezione, né abbinamento richiesta/risposta — li costruisci tu sopra (lezioni 3 e 4).

> [!TIP] Server-Sent Events
> Se solo il server deve inviare (notifiche, punteggi in tempo reale), `EventSource` (Server-Sent Events) è più semplice: HTTP semplice, riconnessione automatica, solo testo.

```quiz id=ws-browser-q1 type=single skill=ws-browser
? Che cosa succede se chiami `socket.send()` mentre `readyState` è CONNECTING?
+ Lancia un errore (InvalidStateError)
- Il messaggio viene messo in coda automaticamente
- Il messaggio viene inviato via HTTP
- Non succede nulla e non viene sollevato nessun errore
> Aspetta l'evento open (o controlla readyState) prima di inviare.
```

```quiz id=ws-browser-q2 type=single skill=ws-browser
? Un evento close riporta il codice 1006. Che cosa suggerisce?
+ La connessione è caduta in modo anomalo (nessun frame di chiusura), per esempio per una perdita di rete
- Una chiusura normale e intenzionale
- Il server ha rifiutato il formato del messaggio
- Il messaggio era troppo grande
> 1006 è riservato alle chiusure anomale rilevate dal client.
```

```exercise
ws-ex-chat-client
```

> [!SUMMARY]
> - `new WebSocket(url)`, poi gli eventi `open`, `message`, `close`, `error`; i metodi `send` e `close`.
> - Controlla `readyState` prima di inviare; esamina i codici di chiusura.
> - Riconnessione e conferme spettano a te; SSE è adatto all'invio solo dal server.
