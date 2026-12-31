---
id: py-ex-greeting
title: Saluto personale
---
## Description
Leggi un nome sulla prima riga e un anno di nascita sulla seconda. Stampa un saluto che dica quanti anni compie la persona nel 2026:

```text
Hello, Ada! In 2026 you turn 36.
```

Non stampare richieste: leggi con un semplice `input()`.

## Objective
Combinare input, conversione e output con f-string.

## Explanation
L'anno va convertito con `int()` prima della sottrazione. Una f-string inserisce entrambi i valori nella frase con la punteggiatura esatta richiesta.

## Hints
1. Chiama `input()` due volte: una per il nome, una per l'anno.
2. L'anno è testo finché non lo converti con `int(...)`.
3. `f"Hello, {name}! In 2026 you turn {2026 - year}."` — controlla ogni spazio e segno di punteggiatura.

## Test names
- Ada
- Linus
