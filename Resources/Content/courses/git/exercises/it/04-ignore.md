---
id: git-ex-ignore
title: Tieni fuori i segreti
---
## Description
Questo script fa il commit di tutto ciò che c'è nella cartella — compreso `.env` (con una chiave API) e la cartella `build/`. Correggilo in modo che:

- un `.gitignore` ignori `.env` e `build/`, e venga a sua volta confermato;
- `.env` e `build/` non entrino **mai** in un commit;
- `app.py` entri nel commit.

## Objective
Usare .gitignore per tenere segreti e file generati fuori dalla storia.

## Explanation
Gli schemi in `.gitignore` vengono esclusi da `git add .`. Il file deve esistere **prima** che i file vengano aggiunti: una volta che un file è stato confermato, ignorarlo in seguito non lo toglie dalla storia.

## Hints
1. Crea `.gitignore` prima di `git add .`.
2. Uno schema per riga: `.env` e `build/`.
3. `printf '.env\nbuild/\n' > .gitignore`.

## Test names
- File confermati
- Il segreto non è mai nella storia
