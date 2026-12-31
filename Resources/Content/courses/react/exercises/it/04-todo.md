---
id: react-ex-todo
title: Lista di cose da fare con un form controllato
---
## Description
Completa l'app delle cose da fare:

- un form con un `<input name="title">` (controllato) e un pulsante di invio; inviare aggiunge un'attività (ignora i titoli vuoti) e svuota l'input;
- ogni attività è un `<li>` dentro `<ul class="todos">`; cliccare un `<li>` lo alterna, e le attività fatte hanno la classe `done`;
- un `<p class="remaining">` mostra `N left` (le attività non fatte).

## Objective
Combinare input controllati, render di liste con le key e aggiornamenti immutabili dello stato.

## Explanation
L'input è controllato da `title`. Aggiungere costruisce un nuovo array con lo spread; alternare usa `map` per sostituire un elemento con una copia aggiornata. Il conteggio delle rimanenti viene ricavato durante il render.

## Hints
1. Tieni `title` nello stato e collega `value`/`onChange` all'input.
2. `onSubmit`: `preventDefault()`, ignora i titoli vuoti, aggiungi, poi `setTitle("")`.
3. Alterna con `todos.map(t => t.id === id ? { ...t, done: !t.done } : t)`.

## Test names
- Aggiunge attività e svuota l'input
- Il clic alterna lo stato «fatto»
