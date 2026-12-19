---
id: sui-ex-state
title: Stato derivato
---
## Description
Un view model memorizza solo la fonte di verità: `items` e `query`. Aggiungi proprietà **calcolate** invece di stato memorizzato in più:

- `visible`: gli elementi il cui nome contiene `query` (senza distinzione tra maiuscole e minuscole; una query vuota mostra tutto), ordinati per nome;
- `total`: somma di `price * quantity` di **tutti** gli elementi;
- `badge`: `"empty"` quando non ci sono elementi, altrimenti `"N items"` dove N è la somma delle quantità.

Aggiungi anche un `mutating func setQuantity(_ name: String, to quantity: Int)` che tolga l'elemento quando la quantità è 0 o meno.

## Objective
Ricavare i valori da un'unica fonte di verità.

## Explanation
Le proprietà calcolate non possono mai essere superate: vengono ricalcolate da `items` e `query` ogni volta che SwiftUI le legge. Solo il metodo mutating cambia la fonte di verità.

## Hints
1. Sostituisci i `visible` e `total` memorizzati con proprietà calcolate (`var visible: [Item] { … }`).
2. Filtra con `lowercased().contains(...)` e ordina per nome.
3. `setQuantity` trova l'indice, poi rimuove o aggiorna.

## Test names
- Valori derivati
- Carrello vuoto
