---
id: ml-ex-metrics
title: Metriche di classificazione
---
## Description
Scrivi `report(actual, predicted, positive)` che restituisca un dizionario con `tp`, `fp`, `fn`, `tn`, e `accuracy`, `precision`, `recall`, `f1` arrotondati a 3 decimali. Quando un rapporto dividerebbe per zero, usa `0.0`.

## Objective
Calcolare correttamente la matrice di confusione e le metriche derivate, compresi i casi limite.

## Explanation
Ogni cella della matrice di confusione conta una combinazione di classe reale e prevista. Un modello che non prevede mai la classe positiva ha una precisione indefinita — restituire 0 rende visibile quel fallimento invece di andare in crash.

## Hints
1. Conta TP, FP e FN con espressioni generatore su `zip(actual, predicted)`.
2. Scrivi un helper che restituisca 0.0 quando il denominatore è 0.
3. F1 = 2·P·R / (P + R).

## Test names
- Esempio dello spam
- Non prevede mai positivo
