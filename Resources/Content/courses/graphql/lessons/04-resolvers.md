## Resolvers produce the data

A GraphQL server is a schema plus **resolvers**: one function per field that knows how to fetch it. The engine calls them along the shape of the query — `Query.author`, then `Author.name`, then `Author.books` for that author, then `Book.title` for each book…

With `graphql-js` and `buildSchema`, resolvers can be methods on the objects you return (this is how the practice server works):

```html
<pre id="out"></pre>
<script src="dplib://graphql.js"></script>
<script>
  const db = {
    authors: [{ id: "1", name: "Ada" }, { id: "2", name: "Alan" }],
    books: [{ id: "10", title: "Notes", authorId: "1" }, { id: "11", title: "Computable Numbers", authorId: "2" }, { id: "12", title: "Thinking Machines", authorId: "2" }],
    queries: 0,
  };
  const findBooks = authorId => { db.queries++; return db.books.filter(b => b.authorId === authorId); };

  const schema = graphql.buildSchema(`
    type Author { id: ID!, name: String!, books: [Book!]! }
    type Book { id: ID!, title: String! }
    type Query { authors: [Author!]! }
  `);
  const rootValue = {
    authors: () => db.authors.map(a => ({ ...a, books: () => findBooks(a.id) })),   // a resolver per field
  };
  graphql.graphql({ schema, rootValue, source: "{ authors { name books { title } } }" }).then(result => {
    document.getElementById("out").textContent = JSON.stringify(result.data, null, 2) + "\n\nbook queries: " + db.queries;
  });
</script>
```

## The N+1 problem

Look at the counter: one query for the authors, then **one query per author** for their books. With 100 authors that's 101 database queries — the **N+1 problem**. The standard fix is **batching**: collect all the ids requested during one tick and load them with a single query (Facebook's `DataLoader` library does this), plus per-request caching.

## Protecting a GraphQL API

Because clients write the queries, servers must defend against expensive ones:

- **Depth and complexity limits** (reject `author { books { author { books { … } } } }` nesting);
- **pagination** on list fields (`books(first: 20, after: "…")`, often in the Relay "connection" style);
- **authentication** in the HTTP layer, and **authorisation** inside resolvers (check what the user may see);
- **persisted queries**: in production, accept only pre-registered query hashes;
- disable introspection in production if the schema is private.

```quiz id=gql-res-q1 type=single skill=gql-resolvers
? A query lists 50 posts with their author, and each `Post.author` resolver runs its own database query. How many queries run in total?
+ 51
- 1
- 2
- 50
> One for the posts plus one per post: the N+1 pattern.
```

```quiz id=gql-res-q2 type=multiple skill=gql-resolvers
? Which measures protect a public GraphQL API from abusive queries?
+ Query depth/complexity limits
+ Paginated list fields
+ Authorisation checks inside resolvers
- Returning HTTP 500 for every error
> Limits and pagination bound cost; resolvers enforce who may see what.
```

```exercise
gql-ex-resolvers
```

> [!SUMMARY]
> - Resolvers are per-field functions; the engine calls them following the query shape.
> - Nested lists cause N+1 queries; batch and cache per request (DataLoader).
> - Limit depth/complexity, paginate, and authorise inside resolvers.
