---
id: sb-ex-repository
title: Un repository con paginazione
---
## Description
Completa `ProductRepository` (un sostituto in memoria di un repository Spring Data):

- `save(name, category, price)` assegna gli id 1, 2, 3… e restituisce il prodotto;
- `findById(id)` restituisce un `Optional`;
- `findByCategory(category)` restituisce i prodotti corrispondenti ordinati per prezzo crescente;
- `findAll(page, size, sortBy)` restituisce un record `Page` con i prodotti di quella pagina (partendo da 0), `totalElements` e `totalPages`; `sortBy` vale `"name"` o `"price"`.

Il programma legge i comandi dallo standard input; `main` è già scritto.

## Objective
Implementare i contratti dei repository: Optional, ricerche in stile query derivata e paginazione.

## Explanation
Gli stream esprimono ogni query in modo dichiarativo: filtro, ordinamento, skip/limit per la paginazione. Restituire `Optional` da `findById` rende esplicito a chi chiama il caso «non trovato» — gli stessi contratti che ti dà Spring Data.

## Hints
1. Tieni un contatore `nextId` in `save`.
2. `findById`: `rows.stream().filter(...).findFirst()`.
3. Paginazione: ordina, `skip((long) page * size)`, `limit(size)`; pagine totali = `ceil(count / size)`.

## Test names
- Query
- Paginazione
