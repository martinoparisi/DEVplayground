---
id: js-ex-inventory
title: La classe inventario
---
## Description
Scrivi una classe `Inventory`:

- `add(name, qty)` aggiunge scorte (creando l'articolo se serve) e restituisce l'inventario, così le chiamate si possono concatenare. Solleva un `Error` se `qty` non è un intero positivo.
- `remove(name, qty)` toglie scorte; solleva un `Error` con messaggio `not enough <name>` se non ce ne sono abbastanza.
- `count(name)` restituisce la quantità (0 per gli articoli sconosciuti).
- `toJSON()` restituisce un oggetto semplice `{ name: qty, ... }` con gli articoli in ordine di nome, omettendo quelli a 0.

## Objective
Modellare stato e regole con una classe.

## Explanation
Un oggetto privato `#items` associa i nomi alle quantità. `?? 0` tratta come zero gli articoli sconosciuti. `JSON.stringify` chiama automaticamente un metodo `toJSON()`, quindi i test possono stampare direttamente l'inventario.

## Hints
1. Memorizza le quantità in un campo oggetto, per esempio `#items = {}`.
2. Usa `(this.#items[name] ?? 0) + qty` quando aggiungi; restituisci `this` per permettere la concatenazione.
3. `Number.isInteger(qty) && qty > 0` valida; `Object.keys(...).sort()` ordina i nomi.

## Test names
- Aggiungi e conta
- Rimuovi e JSON
- Errori
