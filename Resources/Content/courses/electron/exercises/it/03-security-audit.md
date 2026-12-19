---
id: el-ex-security-audit
title: Verificare le impostazioni di BrowserWindow
---
## Description
Scrivi `audit(config)` per un oggetto come `{ webPreferences: {...}, url: "...", csp: "..." }` e restituisci l'elenco dei problemi, in quest'ordine:

1. `contextIsolation` è esplicitamente `false` → `"contextIsolation disabled"`
2. `nodeIntegration` è `true` → `"nodeIntegration enabled"`
3. `sandbox` è esplicitamente `false` → `"sandbox disabled"`
4. `webSecurity` è esplicitamente `false` → `"webSecurity disabled"`
5. `url` usa `http:` → `"insecure URL"` (`file:` e `https:` vanno bene)
6. `csp` manca, o non contiene `default-src` → `"missing CSP"`; se permette `'unsafe-inline'` o `'unsafe-eval'` → `"unsafe CSP"`

I valori mancanti di `webPreferences` usano i valori predefiniti sicuri di Electron.

## Objective
Tradurre in codice una lista di controllo per la sicurezza.

## Explanation
Confrontare con `=== false` / `=== true` rispetta i valori predefiniti: un'impostazione omessa è quella sicura. Il controllo della CSP prima richiede che una policy esista, poi segnala le due parole chiave che riattivano gli script iniettati.

## Hints
1. Destruttura con valori predefiniti: `{ webPreferences = {}, url = "", csp }`.
2. Usa confronti rigorosi così i valori mancanti significano «predefinito».
3. Controlla `csp.includes("default-src")` prima di cercare `'unsafe-inline'`/`'unsafe-eval'`.

## Test names
- Configurazioni sicure e non sicure
