---
id: lx-ex-env
title: Configurazione dall'ambiente
---
## Description
Scrivi una funzione `show_config` che stampi la configurazione effettiva di un servizio:

- `PORT` ha come predefinito `8080`, `APP_ENV` `development`, `LOG_LEVEL` `info` (usali se impostati e non vuoti);
- in `production`, un `DATABASE_URL` mancante stampa `error: DATABASE_URL is required` su **stderr** e restituisce `1`;
- altrimenti stampa `port=… env=… log=… db=…` dove `db` vale `set` o `unset` (non stampare mai l'URL).

## Objective
Leggere variabili d'ambiente con valori predefiniti e validarle.

## Explanation
`${VAR:-predefinito}` sostituisce il valore predefinito quando la variabile non è impostata **o è vuota**. I segreti come le stringhe di connessione non vanno mai stampati nei log, quindi la funzione riporta solo se ce n'è uno.

## Hints
1. `local port="${PORT:-8080}"` e lo stesso per gli altri.
2. In produzione, controlla `[ -z "${DATABASE_URL:-}" ]` e scrivi l'errore con `>&2`.
3. Stampa `set`/`unset` invece dell'URL.

## Test names
- Predefiniti e sostituzioni
- La produzione richiede un database
