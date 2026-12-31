---
id: rust-ex-shapes
title: Figure con gli enum
---
## Description
Completa i metodi dell'enum `Shape`:

- `area(&self) -> f64`: cerchio `π r²` (usa `std::f64::consts::PI`), rettangolo `w × h`, triangolo con base `b` e altezza `h` → `b × h / 2`.
- `name(&self) -> &'static str`: `"circle"`, `"rectangle"` o `"triangle"`.

I test stampano le aree con due decimali.

## Objective
Fare match sulle varianti di un enum e destrutturarne i dati.

## Explanation
Ogni ramo del match destruttura esattamente i campi della sua variante. `{ .. }` ignora i campi che non ti servono.

## Hints
1. `match self { Shape::Circle { r } => ..., ... }`.
2. Dentro il ramo, `r` è un `&f64`; l'aritmetica funziona sui riferimenti ai numeri.
3. Usa `{ .. }` in `name` per ignorare i campi.

## Test names
- Aree
