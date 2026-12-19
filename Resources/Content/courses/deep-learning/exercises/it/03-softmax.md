---
id: dl-ex-softmax
title: Softmax e cross-entropy stabili
---
## Description
Scrivi:

- `softmax(logits)` — numericamente stabile (sottrai il massimo prima di elevare a esponente), arrotondata a 4 decimali;
- `cross_entropy(logits, target)` — `−log(softmax[target])`, calcolata in modo stabile come `log(Σ exp(z − max)) − (z_target − max)`, arrotondata a 4 decimali;
- `accuracy(batch_logits, targets)` — frazione di righe il cui logit più grande sta all'indice del target.

Devono funzionare con logit molto grandi come `[1000, 999]` senza overflow.

## Objective
Implementare la matematica dello strato di output usata da ogni classificatore.

## Explanation
Sottrarre il massimo non cambia la softmax (si semplifica nel rapporto) ma evita che `exp` vada in overflow. La forma log-sum-exp della cross-entropy evita di calcolare il `log` di un numero arrotondato a 0.

## Hints
1. Sottrai `max(logits)` da ogni logit prima di `math.exp`.
2. Cross-entropy: `log(sum(exp(z - m))) - (logits[target] - m)`.
3. Per l'accuratezza, trova l'indice dell'arg-max di ogni riga.

## Test names
- Valori
