---
id: py-ex-palindrome
title: Riconoscere i palindromi
---
## Description
Scrivi `is_palindrome(text)` che restituisca `True` se il testo si legge uguale in avanti e all'indietro **ignorando maiuscole, spazi e punteggiatura** (tieni solo lettere e cifre).

`"A man, a plan, a canal: Panama"` è un palindromo; `"Dev Playground"` no. Una stringa vuota conta come palindromo.

## Objective
Normalizzare il testo e confrontarlo con il suo inverso.

## Explanation
`isalnum()` tiene lettere e cifre; unirle con `""` costruisce la stringa normalizzata. `[::-1]` la inverte.

## Hints
1. Prima costruisci una stringa ripulita con sole lettere e cifre, tutte minuscole.
2. `ch.isalnum()` ti dice se un carattere è una lettera o una cifra.
3. Una stringa è un palindromo quando `s == s[::-1]`.

## Test names
- Frase classica
- Non è un palindromo
- Casi limite
