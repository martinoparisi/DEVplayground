---
id: dl-ex-perceptron
title: Addestrare un percettrone
---
## Description
Implementa la regola di apprendimento del percettrone. `train(data, epochs, lr)` riceve `data` come lista di `(inputs, label)` con etichette 0 o 1, parte con tutti i pesi e il bias a 0, e per ogni esempio in ordine:

1. prevede `1 if w·x + b > 0 else 0`;
2. aggiorna `w += lr * (label - prediction) * x` (ogni peso) e `b += lr * (label - prediction)`.

Restituisci `(weights, bias)` dopo il numero di epoche indicato. Scrivi anche `predict(weights, bias, inputs)`.

## Objective
Implementare un singolo neurone e la sua regola di apprendimento.

## Explanation
Quando la previsione è giusta, `error` vale 0 e non cambia nulla; quando è sbagliata, i pesi si spostano verso l'input (o lontano da esso). Per dati linearmente separabili come AND/OR la regola converge.

## Hints
1. `predict` calcola la somma pesata più il bias e applica la soglia a 0.
2. `error = label - prediction` vale -1, 0 o 1.
3. Aggiorna ogni peso con `lr * error * x`, poi il bias.

## Test names
- Impara AND e OR
- Pesi esatti
