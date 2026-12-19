---
id: git-ex-branch-merge
title: Branch di funzionalità e merge
---
## Description
Partendo dopo le righe di preparazione:

1. crea il branch `feature/footer` e spostati lì;
2. aggiungi in fondo a `index.txt` la riga `footer` e fanne il commit con il messaggio `Add footer`;
3. torna su `main` e fai il merge del branch;
4. cancella il branch unito.

## Objective
Usare il flusso branch → commit → merge → cancellazione.

## Explanation
Poiché `main` non si è mosso mentre la funzionalità veniva sviluppata, il merge è un fast-forward. `git branch -d` cancella solo i branch completamente uniti — un controllo di sicurezza integrato.

## Hints
1. `git switch -c feature/footer` crea il branch e ci si sposta.
2. Aggiungi con `echo "footer" >> index.txt`, poi `git commit -am "Add footer"`.
3. `git switch main`, `git merge feature/footer`, `git branch -d feature/footer`.

## Test names
- Main ha il footer
- Branch cancellato
- Commit del footer su main
