---
id: gql-ex-schema
title: Il tuo primo schema
---
## Description
In `schema.js`, usando `graphql.buildSchema`, definisci:

- il tipo `Task` con `id: ID!`, `title: String!`, `done: Boolean!`;
- il tipo `Query` con `tasks(done: Boolean): [Task!]!` (filtra per `done` quando l'argomento è presente) e `task(id: ID!): Task` (null quando non viene trovato).

Assegna lo schema a `window.taskSchema` e i resolver principali a `window.taskRoot`. I dati sono già in `tasks`.

## Objective
Scrivere SDL e i resolver principali corrispondenti.

## Explanation
`buildSchema` analizza l'SDL; l'oggetto root fornisce un resolver per ogni campo di `Query`, che riceve gli argomenti come oggetto. Restituire `null` per un'attività mancante è ammesso perché `task` è nullable.

## Hints
1. Dichiara `type Task { … }` e `type Query { … }` nella stringa SDL.
2. I resolver principali ricevono gli argomenti: `tasks: ({ done }) => …`.
3. Tratta un argomento `done` mancante come «nessun filtro».

## Test names
- Attività tutte e filtrate
- Singola attività e null
- I tipi vengono validati
