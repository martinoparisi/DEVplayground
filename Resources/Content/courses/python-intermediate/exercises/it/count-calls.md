---
id: py2-ex-count-calls
title: Un decoratore che conta le chiamate
---
## Description
Scrivi un decoratore `count_calls` che conti quante volte viene chiamata la funzione decorata. Il conteggio è memorizzato in un attributo `calls` della funzione decorata (che parte da 0). La funzione decorata deve accettare qualsiasi argomento, restituire il risultato originale e mantenere `__name__` e docstring originali. Ogni funzione decorata ha il proprio contatore.

## Objective
Scrivere un decoratore che avvolge qualsiasi funzione e ne mantiene l'identità.

## Explanation
Le funzioni sono oggetti, quindi il wrapper può portarsi dietro il proprio attributo `calls`. Ogni `@count_calls` crea un nuovo `wrapper`, quindi un contatore separato. `*args, **kwargs` inoltra qualsiasi argomento senza modificarlo, e `functools.wraps` copia `__name__` e `__doc__` dall'originale.

## Hints
1. Definisci `wrapper(*args, **kwargs)` dentro `count_calls` e restituiscilo.
2. Imposta `wrapper.calls = 0` prima di restituirlo; all'interno, `wrapper.calls += 1`.
3. Decora `wrapper` con `@functools.wraps(func)`.

## Test names
- Conta e mantiene il nome
- Contatori separati
- Qualsiasi argomento
