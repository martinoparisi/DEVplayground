---
id: ml-ex-gradient-descent
title: Discesa del gradiente con NumPy
---
## Description
Scrivi `fit_linear(x, y, lr=0.1, steps=2000)` che addestri `ŷ = w·x + b` con la discesa del gradiente a batch sull'errore quadratico medio, usando array NumPy (nessun ciclo Python sui dati — solo il ciclo sui passi). Parti da `w = b = 0` e restituisci `(w, b, final_mse)` arrotondati a 3 decimali.

## Objective
Tradurre le formule del gradiente in codice vettorizzato.

## Explanation
`error` è un vettore di residui; i gradienti sono le medie di `2·error·x` e `2·error`. Dopo abbastanza passi i parametri convergono alla soluzione dei minimi quadrati.

## Hints
1. Converti gli input con `np.asarray(..., dtype=float)`.
2. `error = w * x + b - y`, poi aggiorna con `np.mean(error * x)` e `np.mean(error)`.
3. Calcola l'MSE finale e arrotonda tutto a 3 decimali.

## Test names
- Ritrova una retta
- Dati rumorosi
