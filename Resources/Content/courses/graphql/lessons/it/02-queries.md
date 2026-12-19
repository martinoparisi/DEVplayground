## Selezionare i campi

Una query rispecchia la forma dei dati che vuoi. Le selezioni annidate seguono le relazioni, e i campi possono accettare degli **argomenti**:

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

La risposta contiene `data` con esattamente i campi richiesti — niente di più.

## Variabili

Non costruire mai le query concatenando l'input dell'utente. Dichiara delle **variabili** con un tipo, e inviane i valori separatamente:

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

## Alias e frammenti

Gli **alias** rinominano i campi, così puoi chiedere lo stesso campo due volte con argomenti diversi. I **frammenti** danno un nome a una selezione riutilizzabile:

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

Client come Apollo o urql aggiungono la cache, ma il formato in rete è sempre questo: un POST con `{ query, variables, operationName }` e una risposta JSON.

```quiz id=gql-q-q1 type=single skill=gql-queries
? Ti servono due risultati `author` (id 1 e 2) in una sola query. Che cosa usi?
+ Gli alias, per esempio `a: author(id: "1") {…} b: author(id: "2") {…}`
- Due parole chiave `query` nella stessa richiesta
- Un frammento
- Solo le variabili
> Senza alias, due campi con lo stesso nome e argomenti diversi andrebbero in conflitto.
```

```quiz id=gql-q-q2 type=truefalse skill=gql-queries
? Il `data` di una risposta GraphQL ha la stessa struttura annidata della selezione della query.
= true
> La query è un modello per il risultato.
```

```exercise
gql-ex-query
```

> [!SUMMARY]
> - Le query selezionano campi annidati; gli argomenti parametrizzano i campi.
> - Le variabili (`$nome: Tipo!`) mantengono statiche le query e tipizzati gli input.
> - Gli alias rinominano i risultati; i frammenti riusano le selezioni.
