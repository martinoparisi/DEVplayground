---
id: gql-ex-resolvers
title: Eliminare il problema N+1 con il batching
---
## Description
`db.js` simula un database: `loadOrdersByCustomer(ids)` restituisce tutti gli ordini di più clienti in **una sola** chiamata e incrementa `db.calls`. Completa `server.js`:

- schema: `Customer { id: ID!, name: String!, orders: [Order!]! }`, `Order { id: ID!, total: Float! }`, `Query { customers: [Customer!]! }`;
- `Customer.orders` va risolto con un **loader a batch**: raccogli gli id dei clienti richiesti durante lo stesso tick, chiama `loadOrdersByCustomer` una volta con tutti, e risolvi la promise di ogni cliente con i suoi ordini;
- esponi `window.run(query)` che restituisca `graphql.graphql({ schema, rootValue, source: query })` con un loader **nuovo** a ogni chiamata.

Interrogare tutti i clienti con i loro ordini deve chiamare il database **una sola volta**.

## Objective
Implementare lo schema DataLoader.

## Explanation
Ogni resolver `orders` chiede al loader un solo cliente. La prima richiesta programma un microtask; quando questo viene eseguito, tutti i resolver fratelli hanno accodato i loro id, quindi un'unica chiamata al database serve l'intero gruppo. Un loader nuovo per ogni richiesta impedisce che le cache passino da un utente all'altro.

## Hints
1. Tieni un array `pending` di `{ customerId, resolve }`; programma lo svuotamento con `queueMicrotask` quando arriva il primo elemento.
2. Nello svuotamento, chiama `db.loadOrdersByCustomer` una volta con tutti gli id e risolvi ogni promise con gli ordini del suo cliente.
3. Crea il loader dentro `window.run` così ogni query ne riceve uno nuovo.

## Test names
- Dati corretti
- Una chiamata al database per query
