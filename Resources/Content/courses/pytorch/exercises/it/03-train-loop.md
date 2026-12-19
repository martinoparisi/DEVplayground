---
id: pt-ex-train-loop
title: Addestrare un classificatore
---
## Description
I punti dentro un cerchio di raggio 1 sono di classe 1, quelli fuori di classe 0. Il codice di partenza genera i dati. Scrivi `train(X, y)` che costruisca `nn.Sequential(nn.Linear(2, 16), nn.ReLU(), nn.Linear(16, 1))`, lo addestri per 300 epoche sull'intero batch con `BCEWithLogitsLoss` e `Adam(lr=0.05)`, e restituisca il modello addestrato. Il test stampa l'accuratezza in addestramento (deve essere almeno 0.95).

Chiama `torch.manual_seed(0)` all'inizio di `train` così i risultati sono riproducibili.

## Objective
Scrivere il ciclo di addestramento standard di PyTorch.

## Explanation
Lo strato nascosto ReLU permette alla rete di piegare il suo confine di decisione in un cerchio (approssimativo), cosa che un solo strato lineare non può fare. Ogni epoca esegue i cinque passi standard.

## Hints
1. Crea il modello, `nn.BCEWithLogitsLoss()` e `torch.optim.Adam(model.parameters(), lr=0.05)`.
2. Cicla 300 volte: forward, loss, `zero_grad`, `backward`, `step`.
3. Restituisci il modello.

## Test names
- Accuratezza
