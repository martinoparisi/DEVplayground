---
id: c-proj-index-1
title: "Indice di parole 1/3: un array che cresce"
---
## Description
Implementa `StrVec`, un array dinamico di stringhe:

- `vec_init(v)` parte vuoto (`items = NULL`, dimensione e capacità 0);
- `vec_push(v, s)` aggiunge una **copia** di `s`; quando è pieno, la capacità sale a 4 la prima volta, poi **raddoppia** (usa `realloc`); restituisce 0, o -1 se finisce la memoria;
- `vec_get(v, i)` restituisce l'elemento `i`, o `NULL` se fuori dai limiti;
- `vec_free(v)` libera ogni stringa e l'array, e azzera il vettore.

I test aggiungono un `main`.

## Objective
Gestire un buffer che cresce con realloc e possedere le stringhe che memorizza.

## Explanation
Raddoppiare la capacità rende le aggiunte O(1) ammortizzato: l'array viene copiato di rado. Memorizzare copie significa che il vettore possiede le sue stringhe, così chi chiama può riusare i propri buffer e `vec_free` sa esattamente cosa rilasciare.

## Hints
1. Quando `size == capacity`, calcola la nuova capacità e `realloc(v->items, capacity * sizeof *v->items)`.
2. Copia la stringa con `malloc(strlen(s) + 1)` + `strcpy`.
3. `vec_free` libera ogni elemento, poi l'array.

## Test names
- Aggiunta, lettura e crescita
