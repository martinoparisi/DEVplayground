---
id: c-proj-index-2
title: "Indice di parole 2/3: una hash map"
---
## Description
Aggiungi una hash map da stringhe a conteggi, con **concatenamento separato** (ogni bucket è una lista concatenata di `Entry`):

- `map_init(m, bucket_count)` alloca i bucket (tutti `NULL`, usa `calloc`);
- `map_inc(m, key)` cerca la chiave nel suo bucket e ne incrementa il conteggio, oppure inserisce in testa alla lista una copia della chiave con conteggio 1; restituisce il nuovo conteggio (-1 se l'allocazione fallisce); `m->size` conta le chiavi distinte;
- `map_get(m, key)` restituisce il conteggio, o 0;
- `map_free(m)` libera ogni entry, chiave e l'array dei bucket.

Usa l'hash djb2: parti da 5381 e per ogni byte `h = h * 33 + byte`; il bucket è `h % bucket_count`. Il vettore della tappa 1 è ancora nel file.

## Objective
Implementare l'hashing, le catene di collisione e una pulizia completa.

## Explanation
L'hash sceglie un bucket; le collisioni condividono semplicemente una breve lista concatenata, che resta breve quando il numero di bucket è proporzionale al numero di chiavi. Ogni entry possiede una copia della sua chiave, quindi `map_free` rilascia chiavi, entry e infine l'array dei bucket.

## Hints
1. `calloc(bucket_count, sizeof *m->buckets)` dà bucket azzerati (NULL).
2. In `map_inc`, scorri la lista con `strcmp`; se non la trovi, alloca con `malloc` una `Entry`, copia la chiave e inseriscila in testa.
3. In `map_free`, salva `next` prima di liberare ogni entry.

## Test names
- Conteggio con collisioni
- Il vettore funziona ancora
