---
id: js2-ex-config
title: Unire la configurazione in sicurezza
---
## Description
Completa tre funzioni:

- `resolveConfig(user = {})` restituisce un **nuovo** oggetto: `DEFAULTS` sovrascritto da `user`, compreso l'oggetto annidato `server` (un valore dell'utente per `server.compression` non deve far perdere il default `server.timeoutMs`). Valori come `0`, `false` o `""` forniti dall'utente vanno mantenuti. `DEFAULTS` non deve mai cambiare.
- `describe(config)` usa la destrutturazione per restituire `https://api.example:8080 (retries 0, timeout 5000 ms)` — `http` quando `ssl` è false.
- `cityOf(user)` restituisce `user.address.city`, oppure `"unknown"` quando manca qualcosa lungo il percorso (anche quando `user` è `null`).

## Objective
Usare spread, destrutturazione, optional chaining e nullish coalescing.

## Explanation
Fare lo spread di `DEFAULTS` e poi di `user` fa vincere i valori dell'utente, e il `server` annidato ha bisogno della sua unione perché lo spread è superficiale. Lo spread costruisce sempre oggetti nuovi, quindi `DEFAULTS` non viene mai toccato. La destrutturazione annidata nella lista dei parametri estrae `timeoutMs` direttamente da `server`, e `?.` con `??` trasforma qualsiasi anello mancante in `"unknown"`.

## Hints
1. `{ ...DEFAULTS, ...user, server: { ...DEFAULTS.server, ...user.server } }` — lo spread di `undefined` è permesso.
2. Destruttura nei parametri: `function describe({ host, port, ssl, retries, server: { timeoutMs } })`.
3. `user?.address?.city ?? "unknown"`.

## Test names
- L'unione mantiene 0 e false
- describe e cityOf
- I default non cambiano mai
