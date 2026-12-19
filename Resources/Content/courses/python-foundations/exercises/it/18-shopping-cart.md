---
id: py-ex-shopping-cart
title: La classe carrello
---
## Description
Scrivi una classe `Cart`:

- `Cart()` crea un carrello vuoto.
- `add(name, price, quantity=1)` aggiunge articoli. Aggiungere un nome già presente nel carrello ne aumenta la quantità. Solleva `ValueError` se `price` è negativo o `quantity` è minore di 1.
- `remove(name)` rimuove completamente l'articolo; solleva `KeyError` se non è nel carrello.
- `count()` restituisce la quantità totale di articoli.
- `total()` restituisce il prezzo totale, arrotondato a 2 decimali.

## Objective
Progettare una classe che mantiene validi i propri dati.

## Explanation
Un dizionario con il nome dell'articolo come chiave rende immediati «aggiungi altri pezzi dello stesso articolo» e «rimuovi per nome». La validazione in `add` garantisce che il carrello non contenga mai dati impossibili.

## Hints
1. Memorizza gli articoli in un attributo creato in `__init__`, ad esempio un dizionario dal nome a prezzo e quantità.
2. In `add`, prima valida, poi crea la voce oppure aumentane la quantità.
3. `count` e `total` possono essere somme su `self.items.values()`; arrotonda il totale con `round(..., 2)`.

## Test names
- Totali
- Stesso articolo due volte
- Gli input non validi vengono rifiutati
- Rimozione
