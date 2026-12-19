---
id: dl-ex-attention
title: Scaled dot-product attention
---
## Description
Implementa `attention(Q, K, V, mask=None)` con tensori di forma `(token, d)`:

1. punteggi = `Q @ Kᵀ / √d` (d = ultima dimensione di Q);
2. se viene data `mask` (un tensore booleano `(token, token)`), le posizioni in cui vale `False` ricevono `-inf` prima della softmax;
3. pesi = softmax sull'ultima dimensione;
4. restituisci `(weights @ V, weights)`.

Poi scrivi `causal_mask(n)` che restituisca la maschera booleana triangolare inferiore che permette a ogni token di fare attention solo su se stesso e sui token precedenti (come nei modelli in stile GPT).

## Objective
Scrivere l'operazione centrale dei Transformer.

## Explanation
Dividere per √d mantiene i punteggi in un intervallo in cui la softmax non è saturata. Riempire le posizioni mascherate con −∞ rende il loro peso della softmax esattamente 0, quindi con la maschera causale il token *i* mescola solo i value dei token ≤ *i*.

## Hints
1. `scores = Q @ K.transpose(-2, -1) / d ** 0.5`.
2. `scores.masked_fill(~mask, float("-inf"))` applica la maschera.
3. `torch.tril(torch.ones(n, n, dtype=torch.bool))` è la maschera causale.

## Test names
- Pesi dell'attention
