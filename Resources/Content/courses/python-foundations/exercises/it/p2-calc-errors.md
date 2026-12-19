---
id: py-proj-calc-2
title: "Calcolatrice 2/3: gestisci l'input sbagliato"
---
## Description
La tua calcolatrice va in crash con un input sbagliato. Falle stampare invece un messaggio chiaro, esattamente così:

| Input | Output |
|-------|--------|
| `5 / 0` | `Error: division by zero` |
| `2 ^ 3` | `Error: unknown operator ^` |
| `two + 3` | `Error: invalid number` |
| `3 +` | `Error: expected: number operator number` |

Le espressioni valide continuano a stampare il loro risultato come nella tappa 1. Il tuo codice della tappa 1 è già nell'editor.

## Objective
Prevedere ogni errore e gestirlo con eccezioni specifiche.

## Explanation
Ogni errore ha il suo controllo: numero sbagliato di parti, numeri che non si convertono, operatori sconosciuti (sollevati da `calculate`) e divisione per zero. Spostare la logica in `evaluate(line)`, che restituisce una stringa, prepara il ciclo della tappa 3.

## Hints
1. Controlla `len(line.split())` prima di spacchettare: spacchettare il numero sbagliato di parti solleva anch'esso `ValueError`, ma con un significato diverso.
2. Converti i numeri dentro `try`/`except ValueError`; fai sollevare a `calculate` un errore per gli operatori sconosciuti.
3. Metti tutto in una funzione `evaluate(line)` che restituisce il risultato formattato oppure il messaggio di errore.

## Test names
- Continua a calcolare
- Divisione per zero
- Operatore sconosciuto
- Numero non valido
- Operando mancante
