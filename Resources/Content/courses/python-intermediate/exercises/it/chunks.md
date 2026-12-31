---
id: py2-ex-chunks
title: Blocchi pigri
---
## Description
Scrivi un **generatore** `chunks(items, size)` che produca liste di `size` elementi consecutivi presi da qualsiasi iterabile; l'ultima lista può essere più corta. Deve essere pigro: funziona su iteratori infiniti come `itertools.count()`. Un `size` minore di 1 solleva `ValueError`.

## Objective
Scrivere un generatore che consuma il suo input un elemento alla volta.

## Explanation
Il generatore tiene un piccolo `batch` e lo produce ogni volta che è pieno, quindi non ha mai bisogno dell'intero input: ecco perché funziona con un `count()` infinito. Dopo il ciclo, un batch parziale viene prodotto solo se non è vuoto. Il controllo sulla dimensione avviene quando inizia l'iterazione, perché il corpo di un generatore parte solo al primo `next()`.

## Hints
1. Raccogli gli elementi in una lista `batch`; quando `len(batch) == size`, fai `yield batch` e inizia una nuova lista.
2. Dopo il ciclo, produci ciò che resta — ma solo se c'è qualcosa.
3. Controlla `size < 1` all'inizio e `raise ValueError(...)`.

## Test names
- Coppie
- Qualsiasi iterabile
- Funziona in modo pigro
- Casi limite
