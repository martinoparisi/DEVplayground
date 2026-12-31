## Changing data

Writes go through **mutations**. By convention a mutation takes an `input` object and returns the changed object, so the client can update its cache with the fields it selects:

```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;
const gql = async (query, variables) =>
  (await fetch(endpoint, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ query, variables }) })).json();

const added = await gql(`
  mutation AddBook($input: NewBook!) {
    addBook(input: $input) { id title author { name } }
  }`, { input: { title: "Compiling for Humans", year: 1959, authorId: "3" } });
console.log(JSON.stringify(added.data));

const deleted = await gql(`mutation { deleteBook(id: "1") }`);
console.log(JSON.stringify(deleted.data));
```

## Errors

GraphQL reports problems in an `errors` array — usually with HTTP status **200** — and may still return partial `data`:

```javascript
const endpoint = `${process.env.PRACTICE_API}/graphql`;
const gql = async (query, variables) => {
  const response = await fetch(endpoint, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ query, variables }) });
  return { status: response.status, ...(await response.json()) };
};

const typo = await gql(`{ books { title rating } }`);                     // field doesn't exist: validation error
console.log(typo.status, typo.errors[0].message);

const invalid = await gql(`mutation($i: NewBook!) { addBook(input: $i) { id } }`, { i: { title: "Orphan", authorId: "99" } });
console.log(invalid.data, invalid.errors[0].message);                     // resolver error

const missingVar = await gql(`mutation($i: NewBook!) { addBook(input: $i) { id } }`, {});
console.log(missingVar.errors[0].message);
```

Clients must therefore check `errors` even when the HTTP request succeeded. Validation errors (unknown fields, wrong types, missing variables) are caught before any resolver runs; resolver errors (business rules) come from your server code.

```quiz id=gql-mut-q1 type=single skill=gql-mutations
? A GraphQL request returns HTTP 200. Can it still have failed?
+ Yes: check the `errors` array in the JSON body
- No: 200 always means success
- Only if `data` is missing
- Only for mutations
> GraphQL reports field and validation errors in the body.
```

```quiz id=gql-mut-q2 type=single skill=gql-mutations
? Why do mutations usually return the modified object?
+ So the client can select the updated fields and refresh its cache in the same round trip
- Because GraphQL forbids returning booleans
- To make the mutation idempotent
- To avoid using variables
> Returning the object avoids a follow-up query.
```

```exercise
gql-ex-mutation
```

> [!SUMMARY]
> - Mutations take input types and return the changed objects.
> - Errors live in the `errors` array; `data` can be partial; HTTP is often 200.
> - Validation errors happen before execution; resolver errors come from business rules.
