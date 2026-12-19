---
id: llm-ex-bpe
title: Byte-pair encoding
---
## Description
Implementa l'addestramento e la codifica BPE:

- `train_bpe(corpus, merges)`: fai partire ogni parola come lista di caratteri, poi ripeti `merges` volte: conta le coppie adiacenti su tutte le parole (ogni parola contata una volta per ogni sua occorrenza nel corpus), scegli la coppia più frequente (parità: la coppia che viene prima in ordine alfabetico di `a + " " + b`), uniscila ovunque. Restituisci l'elenco delle coppie unite come stringhe `"a+b"`.
- `encode(word, merge_list)`: applica le unioni apprese **in ordine** a una parola nuova e restituiscine i token.

## Objective
Capire come i tokenizer dividono il testo.

## Explanation
Ogni giro conta le coppie e unisce ovunque la vincitrice. Codificare una parola nuova rigioca le unioni nell'ordine appreso, ed è esattamente così che i veri tokenizer BPE trasformano il testo in pezzi del vocabolario.

## Hints
1. Conta le coppie con `Counter(zip(symbols, symbols[1:]))` su ogni parola.
2. Scegli con `min(pairs, key=lambda p: (-count, p[0] + " " + p[1]))` per la regola delle parità.
3. Scrivi un unico helper `merge_pair` e usalo in entrambe le funzioni.

## Test names
- Unioni e codifica
