---
id: cpp-ex-word-count
title: Frequenze delle parole
---
## Description
Leggi tutte le parole dallo standard input (separate da qualsiasi spazio), convertile in minuscolo e stampa ogni parola distinta con il suo conteggio. Ordina per conteggio (dal più alto); le parole con lo stesso conteggio compaiono in ordine alfabetico.

L'input `the cat and The dog` stampa:

```text
the 2
and 1
cat 1
dog 1
```

## Objective
Contare con `std::map`, poi copiare in un `std::vector` e ordinarlo con una lambda.

## Explanation
La map contiene già le parole in ordine alfabetico. `std::stable_sort` riordina per conteggio mantenendo gli elementi uguali nel loro ordine esistente (alfabetico), il che dà gratis la risoluzione delle parità richiesta.

## Hints
1. Converti in minuscolo ogni parola con `std::transform` e `std::tolower` prima di contare.
2. Copia la map in un `std::vector<std::pair<std::string, int>>`.
3. Ordina per `.second` decrescente; `std::stable_sort` mantiene l'ordine alfabetico per le parità.

## Test names
- Maiuscole e minuscole miste
- Più righe
- Parità in ordine alfabetico
