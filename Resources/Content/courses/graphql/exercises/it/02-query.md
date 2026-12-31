---
id: gql-ex-query
title: Query con variabili e alias
---
## Description
Scrivi `async function graphql(query, variables)` che faccia POST su `${PRACTICE_API}/graphql` e restituisca `data` — oppure lanci un `Error` con il primo messaggio d'errore se la risposta ha `errors`.

Poi, con **una sola** query che usa variabili, alias e un frammento, scarica gli autori con id `$a` e `$b` (`"1"` e `"3"`) come `first` e `second`, ciascuno con `name` e i `title` dei suoi libri. Stampa `nome: titolo1, titolo2` per ciascuno.

## Objective
Scrivere una vera chiamata client GraphQL con variabili, alias e frammenti.

## Explanation
Gli alias rendono possibili due selezioni `author` in una sola richiesta, il frammento evita di ripetere la selezione, e le variabili mantengono statica la query mentre gli id cambiano.

## Hints
1. Fai POST di `{ query, variables }` come JSON; lancia un errore su `body.errors`.
2. Dichiara `query TwoAuthors($a: ID!, $b: ID!)`.
3. Usa `first: author(id: $a) { ...AuthorWithBooks }`.

## Test names
- Due autori
- Gli errori vengono lanciati
