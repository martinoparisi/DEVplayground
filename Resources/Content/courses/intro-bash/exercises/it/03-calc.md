---
id: bash-ex-calc
title: Una piccola funzione calcolatrice
---
## Description
Scrivi una funzione `calc A OP B` che stampi il risultato intero per `+`, `-`, `x` (moltiplicazione) e `/` (divisione intera).

- La divisione per zero stampa `error: division by zero` **su stderr** e restituisce lo stato 1.
- Un operatore sconosciuto stampa `error: unknown operator OP` su stderr e restituisce lo stato 2.

I test chiamano la tua funzione dopo il tuo codice.

## Objective
Usare `case`, l'espansione aritmetica, stderr e i codici di ritorno.

## Explanation
`case` sceglie l'operazione; `$(( ))` fa aritmetica intera. I messaggi d'errore vanno su stderr con `>&2`, e codici di ritorno distinti permettono a chi chiama di reagire (`calc 1 / 0 || …`).

## Hints
1. Memorizza gli argomenti in variabili `local`.
2. Usa `case "$op" in +) … ;; x) … ;; esac`.
3. `echo "..." >&2; return 1` per gli errori.

## Test names
- Operazioni
- Errori e codici di stato
