## Le connessioni cadono

Le reti mobili cambiano, i portatili vanno in stop, i server si riavviano. Un client in tempo reale deve **riconnettersi**, e farlo con garbo: aspettare un po', poi sempre di più (**backoff esponenziale**), con un **jitter** casuale così che migliaia di client non si riconnettano nello stesso istante buttando di nuovo giù il server.

```javascript
function backoff(attempt, base = 500, max = 30_000, random = Math.random) {
  const exponential = Math.min(max, base * 2 ** attempt);
  return Math.round(exponential / 2 + random() * exponential / 2);   // "equal jitter"
}

const fixed = () => 0.5;                    // deterministic randomness for the demo
console.log([0, 1, 2, 3, 4, 10].map(a => backoff(a, 500, 30_000, fixed)));
```

Dopo la riconnessione, il client deve anche **risincronizzarsi** (scaricare ciò che ha perso, rientrare nelle stanze).

## Rilevare le connessioni morte

Una connessione può morire in silenzio (nessun frame di chiusura). Gli **heartbeat** la rilevano: il server invia un ping (o un `{type: "ping"}` a livello applicativo) ogni N secondi ed elimina i client che non rispondono; i client fanno lo stesso e si riconnettono quando il server tace.

## Scalare

Un solo processo server può tenere molte migliaia di connessioni inattive, ma ogni connessione è legata a un processo. Con più istanze dietro un load balancer:

- attiva le **sessioni sticky** o un bilanciamento consapevole dei WebSocket;
- condividi i messaggi tra le istanze tramite un sistema **pub/sub** (Redis, NATS, LISTEN/NOTIFY di Postgres), così un messaggio di un client sull'istanza A raggiunge i client sull'istanza B;
- mantieni piccolo e recuperabile lo stato di ogni connessione.

## Sicurezza

- Usa solo **`wss://`** (TLS).
- **Autentica** durante l'handshake (un token di breve durata nell'URL o nel primo messaggio; i cookie con cautela) e controlla i permessi per ogni azione, non solo al momento della connessione.
- Controlla l'header **Origin** per impedire ad altri siti di collegarsi con i cookie dei tuoi utenti (cross-site WebSocket hijacking).
- Valida i messaggi e limitane la dimensione; limita la frequenza dei client.

```quiz id=ws-prod-q1 type=single skill=ws-production
? Perché aggiungere jitter ai ritardi di riconnessione?
+ Per distribuire nel tempo le riconnessioni di molti client invece di averle tutte insieme
- Per rendere più breve ogni ritardo
- Perché i browser lo richiedono
- Per cifrare la connessione
> I nuovi tentativi sincronizzati creano una «mandria in corsa» (thundering herd).
```

```quiz id=ws-prod-q2 type=multiple skill=ws-production
? Quali misure servono in un server WebSocket di produzione?
+ TLS (wss://)
+ Controlli dell'Origin durante l'handshake
+ Heartbeat per eliminare le connessioni morte
- Fidarsi di un id utente inviato in ogni messaggio senza verificarlo
> L'identità deve venire da credenziali autenticate, non da campi forniti dal client.
```

```exercise
ws-ex-backoff
```

> [!SUMMARY]
> - Riconnettiti con backoff esponenziale e jitter, poi risincronizza lo stato.
> - Gli heartbeat rilevano le disconnessioni silenziose.
> - Scala con instradamento sticky e pub/sub; proteggi con wss, autenticazione, controlli dell'origin e validazione.
