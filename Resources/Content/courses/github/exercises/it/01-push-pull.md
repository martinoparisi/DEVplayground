---
id: gh-ex-push-pull
title: Push e pull tra cloni
---
## Description
Scrivi uno script che simuli due sviluppatori che condividono un repository GitHub:

1. crea un repository bare `hub.git` (con `main` come branch predefinito);
2. clonalo come `alice`, fai il commit di `hello.txt` con il contenuto `hello` e il messaggio `Add hello`, e pubblicalo con push (impostando l'upstream);
3. clonalo come `bob`, aggiungi `from bob` in fondo a `hello.txt`, fai il commit con `Bob's change` e push;
4. in `alice`, fai pull della modifica di Bob.

Configura un nome utente e un'email (va bene anche a livello globale: qui HOME è una cartella usa e getta). I test esaminano `alice`.

## Objective
Usare clone, push -u e pull su un remote condiviso.

## Explanation
Entrambi i cloni puntano il loro `origin` a `hub.git`. Bob può fare push perché il suo clone contiene già il commit di Alice; il `pull` di Alice porta poi in fast-forward il suo branch fino a includere il commit di Bob.

## Hints
1. `git init -q --bare hub.git`, poi `git clone -q hub.git alice`.
2. Il primo push richiede `-u origin main`.
3. Torna nella cartella superiore (`cd ..`) tra un clone e l'altro.

## Test names
- Alice ha entrambi i commit
- L'hub ha la stessa storia
