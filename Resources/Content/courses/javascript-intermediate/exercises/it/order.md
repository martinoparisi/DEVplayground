---
id: js2-ex-order
title: Validare un ordine
---
## Description
Scrivi `class ValidationError extends Error` con una proprietà `field`, `name` `"ValidationError"` e messaggio `"<field>: <reason>"`, e `parseOrder(text)`, che analizza un testo JSON e restituisce `{ customer, items, total }` (`total` = somma di `price × qty`, arrotondata a 2 decimali). Lancia un `ValidationError`:

- `body: invalid JSON` quando il testo non si può analizzare — con il `SyntaxError` originale come sua `cause`;
- `customer: is required` quando `customer` manca o è una stringa vuota;
- `items: must not be empty` quando `items` non è un array non vuoto;
- `items[i].qty: must be a positive integer` per il primo articolo con una quantità non valida.

## Objective
Modellare i fallimenti con una sottoclasse di Error e conservare la causa originale.

## Explanation
Ogni fallimento diventa un `ValidationError` il cui `field` dice esattamente cosa non va, così un form potrebbe evidenziarlo. Il fallimento del JSON conserva come `cause` il `SyntaxError` del parser, che viene passato al costruttore di `Error`. Arrotondare con `Math.round(x * 100) / 100` mantiene il totale un numero.

## Hints
1. Il costruttore chiama `super(`${field}: ${reason}`, options)` così `{ cause }` arriva a `Error`.
2. Racchiudi in `try/catch` solo `JSON.parse`; valida dopo, nell'ordine.
3. `Number.isInteger(item.qty) && item.qty > 0`; arrotonda con `Math.round(total * 100) / 100`.

## Test names
- Ordine valido
- Ogni errore di validazione
