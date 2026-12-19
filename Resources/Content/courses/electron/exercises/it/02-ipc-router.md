---
id: el-ex-ipc-router
title: Un router IPC che valida
---
## Description
Scrivi `createRouter()` che restituisca `{ handle(channel, schema, fn), invoke(channel, payload) }`:

- `schema` associa i nomi dei campi alle stringhe `typeof` attese (per esempio `{ title: "string", done: "boolean" }`); ogni campo è obbligatorio e **non sono ammessi campi in più**;
- `invoke` si risolve in `{ ok: true, result }` con il valore (eventualmente async) restituito dal gestore;
- un canale sconosciuto → `{ ok: false, error: "unknown channel <nome>" }`;
- un payload che non è un oggetto semplice o non corrisponde allo schema → `{ ok: false, error: "invalid payload" }`;
- un gestore che lancia un errore → `{ ok: false, error: <messaggio> }`.

## Objective
Trattare i messaggi del renderer come input non fidato e validarli nel processo main.

## Explanation
Una `Map` (invece di un oggetto semplice) evita che chiavi del prototipo come `__proto__` vengano trattate come canali. La validazione controlla il tipo di ogni campo e rifiuta quelli in più, così un renderer compromesso non può infilare opzioni inattese nel gestore.

## Hints
1. Memorizza `{ schema, fn }` per canale in una `Map`.
2. Valida: oggetto semplice, stesso numero di chiavi dello schema, ogni chiave presente nello schema con il `typeof` giusto.
3. Racchiudi la chiamata al gestore in try/catch e fai `await`.

## Test names
- Instradamento e validazione
