---
id: pt-ex-autograd
title: Gradienti con autograd
---
## Description
Scrivi `minimize(start, lr=0.1, steps=100)` che trovi il minimo di `f(x) = (x - 3)² + 2` con la discesa del gradiente usando **autograd** (non una derivata scritta a mano). Parti da `start`, aggiorna `x` dentro `torch.no_grad()`, azzera il gradiente a ogni passo, e restituisci `(x, f(x))` arrotondati a 3 decimali.

Scrivi anche `gradient_at(x)` che restituisca `df/dx` in `x` calcolato con `backward()`.

## Objective
Usare correttamente requires_grad, backward, .grad, no_grad e zero_.

## Explanation
Autograd calcola `df/dx = 2(x − 3)` dalle operazioni registrate. Aggiornare dentro `no_grad` tiene l'aggiornamento fuori dal grafo, e azzerare impedisce ai gradienti di accumularsi tra un passo e l'altro.

## Hints
1. `torch.tensor(float(x), requires_grad=True)`, calcola `f`, chiama `.backward()`, leggi `.grad`.
2. Nel ciclo: forward, backward, aggiornamento in `torch.no_grad()`, poi `x.grad.zero_()`.
3. Arrotonda con `round(t.item(), 3)`.

## Test names
- Gradiente e minimo
- Usa autograd
