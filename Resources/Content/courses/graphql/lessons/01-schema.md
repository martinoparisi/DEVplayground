## One endpoint, a typed schema

With REST, each URL returns a fixed shape, and you often need several requests (or get more data than you need). **GraphQL** exposes a single endpoint and a **schema** describing every type and field; clients send a query describing *exactly* the data they want, and get back JSON with the same shape.

The schema is written in **SDL** (Schema Definition Language). This is the schema of Dev Playground's practice server:

```graphql norun
"A person who wrote at least one book."
type Author {
  id: ID!
  name: String!
  born: Int
  books: [Book!]!
}

type Book {
  id: ID!
  title: String!
  year: Int
  author: Author!
}

type Query {
  books(authorId: ID, since: Int): [Book!]!
  book(id: ID!): Book
  authors: [Author!]!
  author(id: ID!): Author
}

input NewBook { title: String!  year: Int  authorId: ID! }

type Mutation {
  addBook(input: NewBook!): Book!
  deleteBook(id: ID!): Boolean!
}
```

- Scalar types: `ID`, `String`, `Int`, `Float`, `Boolean` (servers can add custom ones like `DateTime`).
- `!` means **non-null**; `[Book!]!` is a non-null list of non-null books.
- `Query` and `Mutation` are the entry points for reading and writing; `input` types group arguments.
- Strings above a type (`"A person…"`) are documentation that tools display.

## Running GraphQL in the browser

GraphQL is a specification; `graphql-js` is its reference implementation, bundled offline in Dev Playground. Press **Preview**: this page builds a schema, runs a query and prints the JSON result.

```html
<pre id="out">…</pre>
<script src="dplib://graphql.js"></script>
<script>
  const schema = graphql.buildSchema(`
    type Planet { name: String!, moons: Int! }
    type Query { planets(minMoons: Int = 0): [Planet!]! }
  `);
  const data = [{ name: "Earth", moons: 1 }, { name: "Mars", moons: 2 }, { name: "Jupiter", moons: 95 }];
  const rootValue = { planets: ({ minMoons }) => data.filter(p => p.moons >= minMoons) };

  graphql.graphql({ schema, rootValue, source: "{ planets(minMoons: 2) { name moons } }" })
    .then(result => { document.getElementById("out").textContent = JSON.stringify(result, null, 2); });
</script>
```

```quiz id=gql-schema-q1 type=single skill=gql-schema
? A field is declared `tags: [String]!`. Which value is **not** allowed?
+ `null` for the whole field
- `[]`
- `["a", null]`
- `["a", "b"]`
> The list itself is non-null, but its items may be null.
```

```quiz id=gql-schema-q2 type=multiple skill=gql-schema
? Which are advantages of GraphQL over a set of REST endpoints?
+ Clients fetch exactly the fields they need in one request
+ A typed schema documents and validates every query
- Caching by URL is simpler
- No server code is required
> HTTP caching by URL is actually easier with REST; GraphQL needs other caching strategies.
```

```exercise
gql-ex-schema
```

> [!SUMMARY]
> - GraphQL = one endpoint + a typed schema; clients choose the shape of the response.
> - SDL defines object, input and scalar types; `!` is non-null, `[T]` is a list.
> - `Query` and `Mutation` are the entry points.
