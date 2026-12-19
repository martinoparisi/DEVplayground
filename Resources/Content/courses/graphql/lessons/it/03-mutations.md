## Modificare i dati

Le scritture passano dalle **mutation**. Per convenzione una mutation accetta un oggetto `input` e restituisce l'oggetto modificato, così il client può aggiornare la propria cache con i campi che seleziona:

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

## Errori

GraphQL riporta i problemi in un array `errors` — di solito con lo stato HTTP **200** — e può comunque restituire `data` parziali:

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

I client devono quindi controllare `errors` anche quando la richiesta HTTP è riuscita. Gli errori di validazione (campi sconosciuti, tipi sbagliati, variabili mancanti) vengono intercettati prima che venga eseguito qualsiasi resolver; gli errori dei resolver (regole di business) arrivano dal codice del tuo server.

```quiz id=gql-mut-q1 type=single skill=gql-mutations
? Una richiesta GraphQL restituisce HTTP 200. Può comunque essere fallita?
+ Sì: controlla l'array `errors` nel corpo JSON
- No: 200 significa sempre successo
- Solo se manca `data`
- Solo per le mutation
> GraphQL riporta nel corpo gli errori sui campi e di validazione.
```

```quiz id=gql-mut-q2 type=single skill=gql-mutations
? Perché le mutation di solito restituiscono l'oggetto modificato?
+ Così il client può selezionare i campi aggiornati e aggiornare la cache nello stesso giro
- Perché GraphQL vieta di restituire booleani
- Per rendere la mutation idempotente
- Per evitare di usare le variabili
> Restituire l'oggetto evita una query successiva.
```

```exercise
gql-ex-mutation
```

> [!SUMMARY]
> - Le mutation accettano tipi input e restituiscono gli oggetti modificati.
> - Gli errori stanno nell'array `errors`; `data` può essere parziale; HTTP spesso è 200.
> - Gli errori di validazione avvengono prima dell'esecuzione; quelli dei resolver vengono dalle regole di business.
