## Selecting fields

A query mirrors the shape of the data you want. Nested selections follow relationships, and fields can take **arguments**:

```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;

async function graphql(query, variables) {
  const response = await fetch(endpoint, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ query, variables }),
  });
  return response.json();
}

const result = await graphql(`{
  author(id: "2") {
    name
    books { title year }
  }
}`);
console.log(JSON.stringify(result, null, 2));
```

The response contains `data` with exactly the requested fields — nothing more.

## Variables

Never build queries by concatenating user input. Declare **variables** with types, and send their values separately:

```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;
const query = `
  query BooksSince($year: Int!) {
    books(since: $year) { title year author { name } }
  }`;
const response = await fetch(endpoint, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ query, variables: { year: 1940 } }),
});
const { data } = await response.json();
for (const book of data.books) console.log(book.year, book.title, "—", book.author.name);
```

## Aliases and fragments

**Aliases** rename fields, so you can ask for the same field twice with different arguments. **Fragments** name a reusable selection:

```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;
const query = `
  fragment BookSummary on Book { title year }
  {
    early: books(authorId: "1") { ...BookSummary }
    turing: books(authorId: "2") { ...BookSummary }
  }`;
const { data } = await (await fetch(endpoint, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ query }) })).json();
console.log(Object.keys(data), data.turing.length, "books by Turing");
```

Clients like Apollo or urql add caching, but the wire format is always this: a POST with `{ query, variables, operationName }` and a JSON response.

```quiz id=gql-q-q1 type=single skill=gql-queries
? You need two `author` results (ids 1 and 2) in one query. What do you use?
+ Aliases, e.g. `a: author(id: "1") {…} b: author(id: "2") {…}`
- Two `query` keywords in the same request
- A fragment
- Variables only
> Without aliases, two fields with the same name and different arguments would conflict.
```

```quiz id=gql-q-q2 type=truefalse skill=gql-queries
? A GraphQL response's `data` has the same nesting as the query's selection set.
= true
> The query is a template for the result.
```

```exercise
gql-ex-query
```

> [!SUMMARY]
> - Queries select nested fields; arguments parameterise fields.
> - Variables (`$name: Type!`) keep queries static and inputs typed.
> - Aliases rename results; fragments reuse selections.
