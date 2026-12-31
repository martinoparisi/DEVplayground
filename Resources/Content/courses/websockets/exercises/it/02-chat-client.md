---
id: ws-ex-chat-client
title: Una pagina di chat
---
## Description
Scrivi `chat.js` per la pagina:

- collegati a `PRACTICE_WS`; quando la connessione è aperta, abilita il pulsante `#send` (all'inizio è disabilitato);
- inviare `#form` manda `{"type": "chat", "user": "me", "text": <valore dell'input>}` come JSON (ignora il testo vuoto) e svuota `#text`;
- ogni messaggio in arrivo che è JSON con `type === "chat"` viene aggiunto a `#messages` come `<li>utente: testo</li>` (usa `textContent`, mai `innerHTML`); tutto il resto viene ignorato.

## Objective
Usare l'API WebSocket del browser con un piccolo protocollo JSON.

## Explanation
La pagina abilita l'invio solo quando la connessione è aperta, mostra i messaggi in sicurezza con `textContent` (un messaggio di chat che contiene `<img onerror=…>` resta testo) e filtra per tipo di messaggio così l'altro traffico (come gli avvisi `joined` del server) viene ignorato.

## Hints
1. Abilita il pulsante nel gestore di `open`.
2. Analizza i dati in arrivo dentro un try/catch e controlla `type === "chat"`.
3. Nel gestore dell'invio: `preventDefault()`, invia il JSON, svuota l'input.

## Test names
- Si collega e abilita l'invio
- Mostra in sicurezza i messaggi di chat degli altri
- Invia dal form
