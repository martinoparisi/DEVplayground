---
id: py2-ex-vector
title: Un Vector che si comporta come un tipo integrato
---
## Description
Completa `Vector(*components)` in modo che supporti:

- `repr` → `Vector(3, 4)`; `len`, iterazione e indicizzazione (`v[0]`);
- `v + w` (stessa lunghezza, altrimenti `ValueError("dimensions differ")`), `v * 2` e `2 * v`;
- `==` con un altro `Vector` (il confronto con qualsiasi altra cosa è `False`);
- `abs(v)` → lunghezza euclidea (`abs(Vector(3, 4))` vale `5.0`) e `bool(v)` → `False` solo per il vettore nullo.

## Objective
Implementare i metodi speciali perché una classe funzioni con gli operatori e le funzioni integrate di Python.

## Explanation
Ogni operatore corrisponde a un metodo: `+` → `__add__`, `*` → `__mul__`, e `2 * v` → `__rmul__` perché `int` non sa come moltiplicare un `Vector`. Una volta che esiste `__iter__`, gli altri metodi possono ciclare direttamente su `self` — `zip(self, other)`, `math.hypot(*self)`, `any(self)`.

## Hints
1. Inizia con `__repr__`, `__len__`, `__iter__` e `__getitem__` — inoltrano semplicemente alla tupla.
2. `__add__`: controlla le lunghezze, poi `Vector(*(a + b for a, b in zip(self, other)))`.
3. `__rmul__ = __mul__` gestisce `2 * v`; `math.hypot(*self)` calcola la lunghezza.

## Test names
- Operatori
- Uguaglianza e verità
- Errori e somma
