---
id: java-ex-max
title: Massimo e media
---
## Description
Implementa due metodi statici in `Main`:

- `static int max(int[] values)` — il valore più grande (supponi almeno un elemento);
- `static double average(int[] values)` — la media aritmetica.

`main` li chiama già; non modificarlo.

## Objective
Scrivere metodi statici tipizzati con cicli sugli array.

## Explanation
Far partire `best` dal primo elemento (non da 0) gestisce gli array tutti negativi. Convertire in `double` prima di dividere evita la divisione intera.

## Hints
1. Inizializza il massimo con `values[0]`, non con `0`.
2. Il for migliorato `for (int v : values)` visita ogni elemento.
3. `(double) sum / values.length` dà una media con la virgola.

## Test names
- Output
