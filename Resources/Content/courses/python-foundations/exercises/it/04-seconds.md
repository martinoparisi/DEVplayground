---
id: py-ex-seconds
title: Dai secondi a un orologio
---
## Description
Leggi un numero intero di secondi e stampalo come `H:MM:SS` — le ore senza zeri iniziali, minuti e secondi sempre con due cifre.

| Input | Output |
|-------|--------|
| `3725` | `1:02:05` |
| `59` | `0:00:59` |

## Objective
Usare `//` e `%` per dividere una quantità in unità.

## Explanation
`// 3600` conta le ore intere; `% 3600` tiene ciò che avanza, e `// 60` lo trasforma in minuti. `:02d` porta un intero a due cifre con uno zero iniziale.

## Hints
1. Un'ora ha 3600 secondi e un minuto 60. Quale operatore dà «quante ore intere»?
2. `%` dà ciò che avanza: `total % 3600` è la parte del tempo sotto l'ora.
3. Aggiungi zeri in una f-string: `f"{minutes:02d}"`.

## Test names
- Poco più di un'ora
- Meno di un minuto
- Quasi un giorno
- Zero
