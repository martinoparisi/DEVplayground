---
id: go-ex-temperatures
title: Statistiche delle temperature
---
## Description
La prima riga di input è `n`, seguita da `n` temperature (numeri decimali, separati da spazi o a capo). Stampa minimo, massimo e media con un decimale:

```text
min -2.5 max 12.0 avg 4.8
```

## Objective
Leggere l'input con `fmt.Scan`, ciclare e formattare con `fmt.Printf`.

## Explanation
`fmt.Scan(&t)` legge in `t` il valore successivo separato da spazi. Inizializzare `min`/`max` dal primo valore evita numeri sentinella speciali. `float64(n)` converte il conteggio, perché Go non converte mai implicitamente i tipi numerici.

## Hints
1. Cicla `n` volte e fai `fmt.Scan(&t)` in un `float64`.
2. Usa `i == 0` per inizializzare `min` e `max`.
3. `sum / float64(n)` — Go richiede la conversione esplicita.

## Test names
- Valori misti
- Un solo valore
