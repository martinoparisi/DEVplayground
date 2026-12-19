---
id: php-ex-word-stats
title: Statistiche delle parole
---
## Description
Scrivi `function topWords(string $text, int $n): array` che restituisca un array associativo `parola => conteggio` con le `$n` parole più frequenti (in minuscolo, solo lettere — dividi su tutto ciò che non è una lettera), dalla più frequente e in ordine alfabetico per le parità.

## Objective
Usare `preg_split`, il conteggio con gli array e `uksort`/`uasort`.

## Explanation
`preg_split` con `PREG_SPLIT_NO_EMPTY` estrae le parole. Confrontare array con l'operatore spaceship `<=>` confronta elemento per elemento: conteggio decrescente (nota `$b` per primo), poi parola crescente. `array_slice(..., true)` mantiene le chiavi stringa.

## Hints
1. `preg_split('/[^a-z]+/', strtolower($text), -1, PREG_SPLIT_NO_EMPTY)`.
2. `array_count_values` conta per te.
3. Ordina le chiavi con `uksort` usando `[$counts[$b], $a] <=> [$counts[$a], $b]`.

## Test names
- Parole più frequenti
- Testo breve
