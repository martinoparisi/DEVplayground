---
id: pt-ex-dataset
title: Un Dataset personalizzato
---
## Description
Implementa `WordLengths(Dataset)`: costruito da una lista di parole, ogni elemento è una coppia `(features, label)` dove

- `features` è un tensore float di forma `(2,)`: `[numero di lettere, numero di vocali]` (vocali: a, e, i, o, u, senza distinzione tra maiuscole e minuscole);
- `label` è un tensore float di forma `(1,)`: `1.0` se la parola ha più di 5 lettere, altrimenti `0.0`.

Poi scrivi `batches(words, size)` che restituisca la lista delle somme delle etichette per ogni batch di un `DataLoader` non rimescolato.

## Objective
Implementare `__len__`/`__getitem__` e usare un DataLoader.

## Explanation
A un Dataset basta indicare la propria lunghezza e costruire un esempio su richiesta; il DataLoader impila gli esempi in tensori di batch di forma `(batch, 2)` e `(batch, 1)`.

## Hints
1. `__len__` restituisce il numero di parole.
2. `__getitem__` costruisce `torch.tensor([len(word), vowels], dtype=torch.float32)` e il tensore dell'etichetta.
3. Scorri `DataLoader(dataset, batch_size=size)` e somma le etichette di ogni batch.

## Test names
- Elementi e batch
