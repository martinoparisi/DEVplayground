---
id: gql-ex-mutation
title: Mutations and error handling
kind: write
difficulty: intermediate
runtime: node
lesson: gql-mutations
skills: gql-mutations
---
## Description
Write `async function addBook(title, year, authorId)` that runs the `addBook` mutation with a `NewBook!` variable and returns `{ ok: true, id, author }` (author name) on success, or `{ ok: false, error }` with the first error message.

Then add `"Universal Machines"` (1948) for author `"2"` and an invalid book for author `"42"`, printing both results as JSON, and finally print how many books author 2 has.

## Objective
Write mutations with input variables and handle GraphQL errors.

## Starter
```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;

async function addBook(title, year, authorId) {
  return { ok: true };
}
```

## Solution
```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;

async function request(query, variables) {
  const response = await fetch(endpoint, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ query, variables }) });
  return response.json();
}

async function addBook(title, year, authorId) {
  const body = await request(`
    mutation Add($input: NewBook!) {
      addBook(input: $input) { id author { name } }
    }`, { input: { title, year, authorId } });
  if (body.errors?.length) return { ok: false, error: body.errors[0].message };
  return { ok: true, id: body.data.addBook.id, author: body.data.addBook.author.name };
}

console.log(JSON.stringify(await addBook("Universal Machines", 1948, "2")));
console.log(JSON.stringify(await addBook("Ghost", 2000, "42")));
const { data } = await request(`{ author(id: "2") { books { title } } }`);
console.log(data.author.books.length);
```

## Explanation
The input object travels as a typed variable. Errors raised by the resolver (unknown author) arrive in `errors` with HTTP 200, so the client checks for them explicitly.

## Hints
1. `mutation Add($input: NewBook!) { addBook(input: $input) { id author { name } } }`.
2. Send `variables: { input: { title, year, authorId } }`.
3. Return `{ ok: false, error }` when `body.errors` exists.

## Tests
```test name="Add and validate"
@@expect
{"ok":true,"id":"5","author":"Alan Turing"}
{"ok":false,"error":"No author with id 42"}
3
```
