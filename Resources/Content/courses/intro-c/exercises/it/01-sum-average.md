---
id: c-ex-sum-average
title: Somma e media
---
## Description
Leggi un intero `n`, poi `n` interi. Stampa la loro somma e la loro media con due decimali:

```text
sum 12
average 4.00
```

Per `n = 0`, stampa `sum 0` e `average 0.00`.

## Objective
Usare scanf, un ciclo for e una corretta aritmetica intera/double.

## Explanation
La conversione `(double)sum` fa avvenire la divisione in virgola mobile; senza, `sum / n` verrebbe troncata. Controllare `n > 0` evita la divisione per zero.

## Hints
1. Usa un ciclo `for` che giri `n` volte, chiamando ogni volta `scanf("%d", &x)`.
2. Accumula in un `long sum`.
3. Converti prima di dividere: `(double)sum / n`, e stampa con `%.2f`.

## Test names
- Tre numeri
- Media non intera
- Vuoto
