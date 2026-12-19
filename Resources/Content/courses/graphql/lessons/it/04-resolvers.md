## I resolver producono i dati

Un server GraphQL è uno schema più dei **resolver**: una funzione per campo che sa come ottenerlo. Il motore li chiama seguendo la forma della query — `Query.author`, poi `Author.name`, poi `Author.books` per quell'autore, poi `Book.title` per ogni libro…

Con `graphql-js` e `buildSchema`, i resolver possono essere metodi degli oggetti che restituisci (è così che funziona il server di pratica):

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

## Il problema N+1

Guarda il contatore: una query per gli autori, poi **una query per ogni autore** per i suoi libri. Con 100 autori sono 101 query al database — il **problema N+1**. La soluzione standard è il **batching**: raccogliere tutti gli id richiesti durante un tick e caricarli con un'unica query (la libreria `DataLoader` di Facebook fa proprio questo), più una cache per richiesta.

## Proteggere un'API GraphQL

Poiché le query le scrivono i client, i server devono difendersi da quelle costose:

- **limiti di profondità e complessità** (rifiutare annidamenti come `author { books { author { books { … } } } }`);
- **paginazione** sui campi lista (`books(first: 20, after: "…")`, spesso nello stile «connection» di Relay);
- **autenticazione** nello strato HTTP e **autorizzazione** dentro i resolver (controllare cosa può vedere l'utente);
- **persisted query**: in produzione, accettare solo hash di query registrati in anticipo;
- disattivare l'introspezione in produzione se lo schema è privato.

```quiz id=gql-res-q1 type=single skill=gql-resolvers
? Una query elenca 50 post con il loro autore, e ogni resolver `Post.author` esegue una propria query al database. Quante query vengono eseguite in tutto?
+ 51
- 1
- 2
- 50
> Una per i post più una per ogni post: lo schema N+1.
```

```quiz id=gql-res-q2 type=multiple skill=gql-resolvers
? Quali misure proteggono un'API GraphQL pubblica dalle query abusive?
+ Limiti di profondità/complessità delle query
+ Campi lista paginati
+ Controlli di autorizzazione dentro i resolver
- Restituire HTTP 500 per ogni errore
> Limiti e paginazione contengono il costo; i resolver fanno rispettare chi può vedere cosa.
```

```exercise
gql-ex-resolvers
```

> [!SUMMARY]
> - I resolver sono funzioni per campo; il motore li chiama seguendo la forma della query.
> - Le liste annidate causano query N+1; usa batching e cache per richiesta (DataLoader).
> - Limita profondità/complessità, pagina, e autorizza dentro i resolver.
