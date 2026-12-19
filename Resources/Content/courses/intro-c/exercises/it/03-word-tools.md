---
id: c-ex-word-tools
title: Duplica e metti le maiuscole
---
## Description
Scrivi `char *capitalize_words(const char *text)` che restituisca una copia **appena allocata** di `text` in cui la prima lettera di ogni parola è maiuscola e le altre minuscole (le parole sono separate da spazi). Chi chiama libera il risultato. Restituisci `NULL` se l'allocazione fallisce.

`"hello WORLD  of c"` → `"Hello World  Of C"`

## Objective
Allocare esattamente la memoria necessaria, copiare i caratteri e terminare la stringa.

## Explanation
`strlen(text) + 1` byte lasciano spazio per il terminatore. Un flag ricorda se il prossimo carattere inizia una parola. Restituire un buffer nuovo (invece dell'input) significa che chi chiama può liberarlo — e l'input, che potrebbe essere una stringa letterale, non viene mai modificato.

## Hints
1. `malloc(strlen(text) + 1)` e controlla il NULL.
2. Tieni un flag `int start = 1;` che torna a 1 dopo ogni spazio.
3. Scrivi il `'\0'` finale.

## Test names
- Maiuscole e minuscole miste
- Casi limite
