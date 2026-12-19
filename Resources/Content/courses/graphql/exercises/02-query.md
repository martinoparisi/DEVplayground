---
id: gql-ex-query
title: Query with variables and aliases
kind: write
difficulty: intermediate
runtime: node
lesson: gql-queries
skills: gql-queries
---
## Description
Write `async function graphql(query, variables)` that POSTs to `${PRACTICE_API}/graphql` and returns `data` — or throws an `Error` with the first error message if the response has `errors`.

Then, with **one** query using variables, aliases and a fragment, fetch the authors with ids `$a` and `$b` (`"1"` and `"3"`) as `first` and `second`, each with `name` and their books' `title`. Print `name: title1, title2` for each.

## Objective
Write a real GraphQL client call with variables, aliases and fragments.

## Starter
```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;

async function graphql(query, variables) {
  return {};
}
```

## Solution
```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;

async function graphql(query, variables) {
  const response = await fetch(endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ query, variables }),
  });
  const body = await response.json();
  if (body.errors?.length) throw new Error(body.errors[0].message);
  return body.data;
}

const data = await graphql(`
  fragment AuthorWithBooks on Author { name books { title } }
  query TwoAuthors($a: ID!, $b: ID!) {
    first: author(id: $a) { ...AuthorWithBooks }
    second: author(id: $b) { ...AuthorWithBooks }
  }`, { a: "1", b: "3" });

for (const author of [data.first, data.second]) {
  console.log(`${author.name}: ${author.books.map(b => b.title).join(", ")}`);
}
```

## Explanation
Aliases make two `author` selections possible in one request, the fragment avoids repeating the selection, and variables keep the query static while the ids change.

## Hints
1. POST `{ query, variables }` as JSON; throw on `body.errors`.
2. Declare `query TwoAuthors($a: ID!, $b: ID!)`.
3. Use `first: author(id: $a) { ...AuthorWithBooks }`.

## Tests
```test name="Two authors"
@@expect
Ada Lovelace: Notes on the Analytical Engine
Grace Hopper: The Education of a Computer
```
```test name="Errors are thrown" hidden
@@append
try { await graphql("{ nope }"); } catch (e) { console.log("error:", e.message); }
@@expect
Ada Lovelace: Notes on the Analytical Engine
Grace Hopper: The Education of a Computer
error: Cannot query field "nope" on type "Query".
```
