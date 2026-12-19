## Perché il codice asincrono

Alcune operazioni richiedono tempo: una richiesta di rete, la lettura di un file, un timer. JavaScript esegue il tuo codice su **un solo thread**. Se aspettasse semplicemente una richiesta di 2 secondi, l'intera pagina si bloccherebbe. Invece **avvia** l'operazione, continua a eseguire altro codice e gestisce il risultato più tardi. Questa è la programmazione asincrona.

## L'event loop in un esempio

```javascript
console.log("1: start");
setTimeout(() => console.log("3: timer callback"), 0);
console.log("2: end of script");
```

Anche con un ritardo di 0 ms la callback viene eseguita **dopo** che lo script corrente è terminato. `setTimeout` registra la callback; l'**event loop** la esegue quando lo stack delle chiamate è vuoto. Le callback asincrone aspettano sempre che il codice in esecuzione finisca.

## Promise

Una **promise** rappresenta un valore che sarà disponibile più tardi. È *pending*, poi *fulfilled* con un valore oppure *rejected* con un errore. `then` registra cosa fare con il valore; `catch` gestisce gli errori:

```javascript
function delay(ms, value) {
  return new Promise((resolve) => setTimeout(() => resolve(value), ms));
}

delay(100, "data loaded")
  .then((result) => {
    console.log(result);
    return result.length;
  })
  .then((length) => console.log("length:", length))
  .catch((error) => console.log("failed:", error.message));
console.log("requested…");
```

"requested…" viene stampato per primo: la promise si risolve più tardi.

## async e await

`async`/`await` permette di scrivere la stessa cosa come codice lineare. Dentro una funzione `async`, `await promise` mette in pausa **quella funzione** finché la promise non si risolve, poi restituisce il suo valore — senza bloccare nient'altro.

```javascript
const delay = (ms, value) => new Promise((resolve) => setTimeout(() => resolve(value), ms));

async function loadDashboard() {
  const user = await delay(100, { name: "Ada" });
  const stats = await delay(100, { lessons: 12 });
  return `${user.name} finished ${stats.lessons} lessons`;
}

loadDashboard().then(console.log);
console.log("loading…");
```

Una funzione `async` restituisce sempre una promise.

## Errori con try/catch

Le promise rifiutate diventano eccezioni nel punto dell'`await`, quindi le gestisci con il normale `try`/`catch`:

```javascript
function fetchScore(id) {
  return new Promise((resolve, reject) => {
    setTimeout(() => (id > 0 ? resolve(id * 10) : reject(new Error("invalid id"))), 50);
  });
}

async function main() {
  try {
    console.log(await fetchScore(4));
    console.log(await fetchScore(-1));
  } catch (error) {
    console.log("Error:", error.message);
  }
}
main();
```

## Eseguire attività in parallelo

Gli `await` in sequenza sommano i tempi di attesa. Le attività indipendenti possono partire insieme ed essere attese con `Promise.all`:

```javascript
const delay = (ms, value) => new Promise((resolve) => setTimeout(() => resolve(value), ms));

async function main() {
  const started = Date.now();
  const [a, b] = await Promise.all([delay(200, "A"), delay(200, "B")]);
  console.log(a, b, Date.now() - started < 350 ? "in parallel" : "sequential");
}
main();
```

> [!MISTAKE] Dimenticare await
> `const user = fetchUser();` ti dà una **promise**, non l'utente. `user.name` allora è `undefined`. Se un valore appare come `Promise { <pending> }`, manca un `await`.

```quiz id=js-async-q1 type=predict skill=js-async
? Che cosa stampa?
~~~
console.log("A");
setTimeout(() => console.log("B"), 0);
Promise.resolve().then(() => console.log("C"));
console.log("D");
~~~
= A
= D
= C
= B
> Il codice sincrono viene eseguito per primo (A, D). Le callback delle promise (microtask) vengono eseguite prima di quelle dei timer, quindi C viene prima di B.
```

```quiz id=js-async-q2 type=single skill=js-async
? Che cosa restituisce una funzione `async`?
- Direttamente il suo valore di ritorno
+ Una promise del suo valore di ritorno
- `undefined`
> Chi la chiama deve usare `await` (o `.then`) per ottenere il valore.
```

```quiz id=js-async-q3 type=truefalse skill=js-async
? `await` blocca l'intero programma finché la promise non si risolve.
= false
> Sospende solo la funzione async in cui compare; il resto del codice e gli eventi continuano a girare.
```

```exercise
js-ex-async-order
```

> [!SUMMARY]
> - JavaScript ha un solo thread; il lavoro lento è asincrono ed è gestito dall'event loop.
> - Le promise rappresentano valori futuri; `then`/`catch` li consumano.
> - `async`/`await` rende il codice asincrono leggibile dall'alto in basso; usa `try`/`catch` per gli errori.
> - `Promise.all` esegue in contemporanea attività indipendenti.
