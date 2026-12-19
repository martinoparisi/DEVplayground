---
id: dl-ex-backprop
title: I gradienti di un neurone
---
## Description
Per un singolo neurone sigmoide `ŷ = σ(w·x + b)` con loss `L = (ŷ − y)²`, scrivi `gradients(w, b, x, y)` che restituisca `(lista di dL/dw, dL/db)` arrotondati a 4 decimali, usando la regola della catena (nessuna approssimazione numerica).

Poi scrivi `numeric_check(w, b, x, y, eps=1e-6)` che stimi `dL/db` con una differenza centrale `(L(b+eps) − L(b−eps)) / (2·eps)` e la restituisca arrotondata a 4 decimali — dovrebbe corrispondere.

## Objective
Applicare la regola della catena attraverso un'attivazione e una loss.

## Explanation
`dL/dz = 2(ŷ − y) · σ(z)(1 − σ(z))`; poi `dL/dwᵢ = dL/dz · xᵢ` e `dL/db = dL/dz`. Un controllo numerico (gradient checking) è il modo per verificare una backpropagation scritta a mano.

## Hints
1. Calcola l'output, poi `d_z = 2 * (out - y) * out * (1 - out)`.
2. Moltiplica per ogni input per i gradienti dei pesi.
3. Il controllo numerico valuta la loss in `b + eps` e `b − eps`.

## Test names
- L'analitico corrisponde al numerico
