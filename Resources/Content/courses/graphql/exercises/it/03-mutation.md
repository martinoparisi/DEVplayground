---
id: gql-ex-mutation
title: Mutation e gestione degli errori
---
## Description
Scrivi `async function addBook(title, year, authorId)` che esegua la mutation `addBook` con una variabile `NewBook!` e restituisca `{ ok: true, id, author }` (nome dell'autore) in caso di successo, oppure `{ ok: false, error }` con il primo messaggio d'errore.

Poi aggiungi `"Universal Machines"` (1948) per l'autore `"2"` e un libro non valido per l'autore `"42"`, stampando entrambi i risultati come JSON, e infine stampa quanti libri ha l'autore 2.

## Objective
Scrivere mutation con variabili di input e gestire gli errori GraphQL.

## Explanation
L'oggetto di input viaggia come variabile tipizzata. Gli errori sollevati dal resolver (autore sconosciuto) arrivano in `errors` con HTTP 200, quindi il client li controlla in modo esplicito.

## Hints
1. `mutation Add($input: NewBook!) { addBook(input: $input) { id author { name } } }`.
2. Invia `variables: { input: { title, year, authorId } }`.
3. Restituisci `{ ok: false, error }` quando esiste `body.errors`.

## Test names
- Aggiungere e validare
