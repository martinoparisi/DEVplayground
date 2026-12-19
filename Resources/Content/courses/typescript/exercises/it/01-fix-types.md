---
id: ts-ex-fix-types
title: Correggi gli errori di tipo
---
## Description
Questo programma non supera il controllo dei tipi. Eseguilo per vedere gli errori, poi correggi **tipi e chiamate** in modo che compili e stampi:

```text
Total: 36.40
Items: 3
```

Mantieni le annotazioni — correggi il codice in modo che concordi con esse, non toglierle e non usare `any`.

## Objective
Leggere gli errori di tipo e correggere il codice che indicano.

## Explanation
Tre incongruenze: una stringa dentro un `number[]`, un risultato `number` memorizzato in una variabile `string` e una stringa passata dove `describe` si aspetta un numero. Ogni messaggio d'errore indica il tipo atteso e quello effettivo.

## Hints
1. Leggi il primo errore: quale valore dell'array non è un numero?
2. `total` restituisce `number` — quale dovrebbe essere il tipo di `sum`?
3. `describe` vuole un numero; passa direttamente `prices.length`.

## Test names
- Compila e stampa i totali
