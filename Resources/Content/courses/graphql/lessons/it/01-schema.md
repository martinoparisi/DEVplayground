## Un endpoint, uno schema tipizzato

Con REST, ogni URL restituisce una forma fissa, e spesso servono più richieste (o ottieni più dati di quanti te ne servano). **GraphQL** espone un unico endpoint e uno **schema** che descrive ogni tipo e campo; i client inviano una query che descrive *esattamente* i dati che vogliono, e ricevono un JSON con la stessa forma.

Lo schema è scritto in **SDL** (Schema Definition Language). Questo è lo schema del server di pratica di Dev Playground:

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

- Tipi scalari: `ID`, `String`, `Int`, `Float`, `Boolean` (i server possono aggiungerne di personalizzati come `DateTime`).
- `!` significa **non nullo**; `[Book!]!` è una lista non nulla di libri non nulli.
- `Query` e `Mutation` sono i punti d'ingresso per leggere e scrivere; i tipi `input` raggruppano gli argomenti.
- Le stringhe sopra un tipo (`"A person…"`) sono documentazione che gli strumenti mostrano.

## Eseguire GraphQL nel browser

GraphQL è una specifica; `graphql-js` è la sua implementazione di riferimento, inclusa offline in Dev Playground. Premi **Anteprima**: questa pagina costruisce uno schema, esegue una query e stampa il risultato JSON.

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
? Un campo è dichiarato `tags: [String]!`. Quale valore **non** è ammesso?
+ `null` per l'intero campo
- `[]`
- `["a", null]`
- `["a", "b"]`
> La lista stessa non è nulla, ma i suoi elementi possono esserlo.
```

```quiz id=gql-schema-q2 type=multiple skill=gql-schema
? Quali sono i vantaggi di GraphQL rispetto a un insieme di endpoint REST?
+ I client scaricano esattamente i campi che servono in una sola richiesta
+ Uno schema tipizzato documenta e valida ogni query
- La cache per URL è più semplice
- Non serve codice lato server
> La cache HTTP per URL in realtà è più facile con REST; GraphQL richiede altre strategie di cache.
```

```exercise
gql-ex-schema
```

> [!SUMMARY]
> - GraphQL = un endpoint + uno schema tipizzato; i client scelgono la forma della risposta.
> - SDL definisce tipi oggetto, input e scalari; `!` è non nullo, `[T]` è una lista.
> - `Query` e `Mutation` sono i punti d'ingresso.
