---
id: js-ex-greeting
title: Saluto con valori predefiniti
---
## Description
Scrivi una **arrow function** `greet(name, greeting)` che restituisca (non stampi) una stringa come `Good morning, Ada!`.

- `greeting` vale `"Hello"` per default.
- `name` vale `"friend"` per default.
- Gli spazi attorno a `name` vengono tolti (`"  Ada "` → `Ada`).

## Objective
Scrivere arrow function con parametri predefiniti e template literal.

## Explanation
I parametri predefiniti si applicano quando un argomento manca (o è `undefined`). Una arrow function con una sola espressione restituisce implicitamente il template literal.

## Hints
1. Dichiara entrambi i parametri con un valore predefinito: `(name = "friend", greeting = "Hello")`.
2. Le stringhe hanno il metodo `trim()`.
3. Restituisci `` `${greeting}, ${name.trim()}!` `` — senza graffe viene restituito automaticamente.

## Test names
- Saluto personalizzato
- Valori predefiniti
- Toglie gli spazi
