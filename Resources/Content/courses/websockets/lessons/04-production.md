## Connections drop

Mobile networks switch, laptops sleep, servers restart. A real-time client must **reconnect**, and do it politely: wait a little, then longer and longer (**exponential backoff**), with random **jitter** so that thousands of clients don't reconnect at the same instant and knock the server over again.

```javascript
function backoff(attempt, base = 500, max = 30_000, random = Math.random) {
  const exponential = Math.min(max, base * 2 ** attempt);
  return Math.round(exponential / 2 + random() * exponential / 2);   // "equal jitter"
}

const fixed = () => 0.5;                    // deterministic randomness for the demo
console.log([0, 1, 2, 3, 4, 10].map(a => backoff(a, 500, 30_000, fixed)));
```

After reconnecting, the client must also **resynchronise** (fetch what it missed, re-join rooms).

## Detecting dead connections

A connection can die silently (no close frame). **Heartbeats** detect it: the server sends a ping (or an app-level `{type: "ping"}`) every N seconds and drops clients that don't answer; clients do the same and reconnect when the server goes quiet.

## Scaling

One server process can hold many thousands of idle connections, but each connection is pinned to one process. With several instances behind a load balancer:

- enable **sticky sessions** or WebSocket-aware load balancing;
- share messages between instances through a **pub/sub** system (Redis, NATS, Postgres LISTEN/NOTIFY), so a message from a client on instance A reaches clients on instance B;
- keep per-connection state small and recoverable.

## Security

- Use **`wss://`** (TLS) only.
- **Authenticate** during the handshake (a short-lived token in the URL or the first message; cookies with care) and check permissions for every action, not just at connect time.
- Check the **Origin** header to block other websites from connecting with your users' cookies (cross-site WebSocket hijacking).
- Validate and size-limit messages; rate-limit clients.

```quiz id=ws-prod-q1 type=single skill=ws-production
? Why add jitter to reconnection delays?
+ To spread reconnections of many clients over time instead of all at once
- To make each delay shorter
- Because browsers require it
- To encrypt the connection
> Synchronised retries create a "thundering herd".
```

```quiz id=ws-prod-q2 type=multiple skill=ws-production
? Which measures belong in a production WebSocket server?
+ TLS (wss://)
+ Origin checks during the handshake
+ Heartbeats to drop dead connections
- Trusting a user id sent in each message without verification
> Identity must come from authenticated credentials, not from client-provided fields.
```

```exercise
ws-ex-backoff
```

> [!SUMMARY]
> - Reconnect with exponential backoff and jitter, then resynchronise state.
> - Heartbeats detect silent disconnects.
> - Scale with sticky routing and pub/sub; secure with wss, auth, origin checks and validation.
