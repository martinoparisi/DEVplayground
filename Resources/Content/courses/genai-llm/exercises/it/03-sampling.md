---
id: llm-ex-sampling
title: Temperatura e top-k
---
## Description
`logits` associa i token a dei punteggi. Scrivi:

- `probabilities(logits, temperature=1.0, top_k=None)`: dividi i logit per la temperatura, tieni solo i `top_k` più alti (tutti se `None`; parità risolte in ordine alfabetico), applica una softmax stabile e restituisci un dict token → probabilità arrotondata a 3 decimali, ordinato dal più probabile al meno probabile;
- `greedy(logits)`: il token più probabile (parità in ordine alfabetico).

## Objective
Controllare la casualità come fanno le API degli LLM.

## Explanation
Dividere per una temperatura sotto 1 allarga le differenze tra i logit, così la softmax concentra la probabilità sui token migliori; sopra 1 le appiattisce. Il top-k toglie semplicemente la coda prima di normalizzare.

## Hints
1. Prima scala: `v / temperature`.
2. Ordina per `(-score, token)` e taglia per il top-k.
3. Sottrai il massimo prima di `math.exp`, poi normalizza.

## Test names
- Temperatura e top-k
