---
id: gh-ex-feature-branch
title: Rebase di un branch di funzionalità
---
## Description
In un nuovo repository `app` (branch `main`):

1. fai il commit di `app.txt` (`v1`) con il messaggio `Initial commit`;
2. crea il branch `feature/login` e fai il commit di `login.txt` (`login form`) con il messaggio `Add login form`;
3. torna su `main` e fai il commit di `README.md` (`# App`) con il messaggio `Add README` (main è andato avanti mentre lavoravi);
4. fai il **rebase** di `feature/login` su `main`;
5. uniscilo in `main` come **fast-forward** (`git merge --ff-only`) e cancella il branch.

Il risultato deve essere una storia lineare.

## Objective
Tenere aggiornato un branch di funzionalità con il rebase e unirlo in modo lineare.

## Explanation
Il rebase riapplica il commit della funzionalità sopra il nuovo `main`, così `main` può semplicemente avanzare fino a esso (`--ff-only` rifiuta qualsiasi altra cosa). Non viene creato nessun commit di merge e la storia resta una linea retta.

## Hints
1. Fai i tre commit nell'ordine descritto, cambiando branch con `git switch`.
2. Sul branch della funzionalità esegui `git rebase main`.
3. Di nuovo su main: `git merge --ff-only feature/login`, poi `git branch -d feature/login`.

## Test names
- Storia lineare
