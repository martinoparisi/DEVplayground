---
id: cpp-ex-top-n
title: I primi N per qualsiasi tipo
---
## Description
Scrivi un template di funzione `topN` che restituisca gli `n` valori più grandi di un vettore, dal più grande. Se `n` è più grande del vettore, restituisci tutti i valori in ordine decrescente. Il vettore in ingresso viene ricevuto **per valore**, quindi puoi ordinarlo.

```cpp
topN(std::vector<int>{4, 9, 1, 7}, 2)   // {9, 7}
```

I test aggiungono un `main` che usa `topN` con `int`, `double` e `std::string`.

## Objective
Scrivere una funzione generica che funzioni per qualsiasi tipo con `<`.

## Explanation
`std::greater<T>()` ordina in modo decrescente per qualsiasi `T` che supporti `>`; `resize(n)` scarta il resto. Poiché `values` è una copia, il vettore di chi chiama resta intatto.

## Hints
1. Inizia con `template <typename T>` e sostituisci `int` con `T`.
2. Ordina in modo decrescente con `std::sort(..., std::greater<T>())` (da `<functional>`).
3. Riduci con `values.resize(n)` solo quando il vettore è più lungo di `n`.

## Test names
- Interi
- Stringhe e double
