---
id: rest-ex-auth
title: Richieste autenticate con nuovi tentativi
---
## Description
Scrivi `async function getSecure(tokens)` che provi ogni token in ordine su `GET /secure` (come `Authorization: Bearer <token>`). Per ogni tentativo stampa `try <token>: <status>`. Restituisci il JSON della risposta per il primo token che ottiene un 200; se nessuno funziona, lancia un `Error("all tokens rejected")`. Non stampare mai per intero un token più lungo di 4 caratteri: stampa i suoi primi 2 caratteri seguiti da `…`.

## Objective
Inviare bearer token, interpretare il 401 ed evitare di far trapelare segreti nei log.

## Explanation
Ogni tentativo invia il token nell'header standard; un 401 significa provare il successivo. Il mascheramento tiene le credenziali fuori dai log — una fonte comune di fughe.

## Hints
1. `fetch(url, { headers: { Authorization: \`Bearer ${token}\` } })`.
2. Restituisci su `response.ok`, altrimenti continua.
3. Maschera i token più lunghi di 4 caratteri.

## Test names
- Il secondo token funziona
- Tutti rifiutati
