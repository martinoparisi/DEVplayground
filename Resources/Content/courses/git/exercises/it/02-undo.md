---
id: git-ex-undo
title: Annullare senza perdere la storia
---
## Description
Lo script qui sotto prepara un repository il cui **ultimo commit** ha introdotto un bug (`price = 0`). Sotto la riga indicata, annulla quel commit **nel modo sicuro per la storia condivisa** — con un nuovo commit — in modo che:

- `shop.txt` contenga di nuovo `price = 10`;
- la storia mantenga tutti e tre i commit (il commit sbagliato resta visibile, più la tua correzione).

Non modificare la parte di preparazione.

## Objective
Preferire revert a reset per i commit pubblicati.

## Explanation
`git revert HEAD` crea un nuovo commit che applica l'inverso dell'ultimo. La storia passa da due a tre commit, e chi aveva già scaricato il commit sbagliato può semplicemente scaricare la correzione. `--no-edit` accetta il messaggio predefinito.

## Hints
1. Un reset toglierebbe dalla storia il commit sbagliato — qui non è permesso.
2. Quale comando crea un *nuovo* commit che ne annulla un altro?
3. `git revert --no-edit HEAD`.

## Test names
- Il file è corretto
- La storia ha tre commit
- Il commit sbagliato è ancora visibile
