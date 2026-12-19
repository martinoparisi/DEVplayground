---
id: lx-ex-permissions
title: Blindare i file
---
## Description
I test creano `deploy.sh`, `secrets.env` e la directory `public`. Scrivi una funzione `secure` che imposti:

- `deploy.sh` → proprietario lettura/scrittura/esecuzione, gruppo lettura/esecuzione, altri niente (`rwxr-x---`);
- `secrets.env` → solo lettura/scrittura per il proprietario (`rw-------`);
- `public` → accesso completo per il proprietario, tutti gli altri possono elencare ed entrare (`rwxr-xr-x`).

## Objective
Tradurre i requisiti sui permessi in chmod.

## Explanation
Ogni cifra è la somma di r (4), w (2) e x (1) per proprietario, gruppo e altri: 7 = rwx, 5 = r-x, 6 = rw-, 0 = niente.

## Hints
1. rwx = 7, r-x = 5, rw- = 6, --- = 0.
2. `chmod 750 deploy.sh`, poi gli altri due.
3. Le directory hanno bisogno di `x` per poterci entrare.

## Test names
- Permessi
