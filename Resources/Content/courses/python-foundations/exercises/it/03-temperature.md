---
id: py-ex-temperature
title: Da Celsius a Fahrenheit
---
## Description
Leggi una temperatura in gradi Celsius (può avere decimali) e stampala in Fahrenheit **con esattamente un decimale**.

La formula è `F = C × 9 / 5 + 32`.

| Input | Output |
|-------|--------|
| `0` | `32.0` |
| `36.6` | `97.9` |

Stampa solo il numero.

## Objective
Convertire l'input nel tipo giusto e formattare un float.

## Explanation
`input()` restituisce testo, quindi prima `float()` lo converte. `:.1f` nella f-string arrotonda a un decimale e lo mostra sempre, così `32` viene stampato come `32.0`.

## Hints
1. `input()` ti dà una stringa — i calcoli richiedono un numero. Quale conversione accetta i decimali?
2. Calcola `celsius * 9 / 5 + 32` dopo aver convertito con `float(...)`.
3. Formatta con una f-string: `f"{value:.1f}"`.

## Test names
- Punto di congelamento
- Temperatura corporea
- Dove le scale si incontrano
