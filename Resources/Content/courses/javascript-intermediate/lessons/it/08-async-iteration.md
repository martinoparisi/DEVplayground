## Dati che arrivano nel tempo

Alcuni dati arrivano a pezzi: pagine di un'API, righe di un file grande, messaggi da un socket. Un **iterabile asincrono** produce i suoi valori uno alla volta, ognuno eventualmente dopo un'attesa. Lo consumi con `for await…of`:

```javascript
const sleep = ms => new Promise(r => setTimeout(r, ms));

async function* ticker(count) {
  for (let i = 1; i <= count; i++) {
    await sleep(10);
    yield `tick ${i}`;
  }
}

(async () => {
  for await (const message of ticker(3)) {
    console.log(message);
  }
  console.log("stream ended");
})();
```

Una `async function*` unisce i due mondi: può fare `await` e può fare `yield`.

## API paginate

Un uso tipico: nascondere la paginazione dietro un semplice ciclo. Chi consuma vede un elemento alla volta e non ha mai a che fare con i numeri di pagina:

```javascript
const PAGES = [["ada", "grace"], ["linus", "margaret"], ["guido"]];
async function fetchPage(n) {
  await new Promise(r => setTimeout(r, 5));
  return { items: PAGES[n] ?? [], next: n + 1 < PAGES.length ? n + 1 : null };
}

async function* allUsers() {
  let page = 0;
  while (page !== null) {
    const { items, next } = await fetchPage(page);
    yield* items;
    page = next;
  }
}

(async () => {
  for await (const user of allUsers()) {
    if (user === "margaret") break;
    console.log(user);
  }
})();
```

`yield*` produce ogni elemento di un iterabile. Grazie alla pigrizia, il `break` ferma il ciclo **prima** che venga richiesta la terza pagina.

```quiz id=js2-aiter-q1 type=predict skill=js2-async-iteration
? Che cosa stampa?
~~~
async function* nums() {
  yield 1;
  yield 2;
  yield 3;
}
(async () => {
  let total = 0;
  for await (const n of nums()) total += n;
  console.log(total);
})();
~~~
= 6
> `for await` riceve a turno 1, 2 e 3 dal generatore asincrono.
```

## Raccogliere e trasformare

I metodi degli array non funzionano direttamente sugli iterabili asincroni, ma piccoli generatori asincroni fanno lo stesso lavoro in modo pigro:

```javascript
async function* fromArray(items) {
  for (const item of items) yield item;
}
async function* map(source, fn) {
  for await (const item of source) yield fn(item);
}
async function* take(source, n) {
  if (n <= 0) return;
  for await (const item of source) {
    yield item;
    if (--n === 0) return;
  }
}
async function toArray(source) {
  const out = [];
  for await (const item of source) out.push(item);
  return out;
}

toArray(take(map(fromArray([1, 2, 3, 4, 5]), x => x * 10), 3)).then(console.log);
```

```quiz id=js2-aiter-q2 type=single skill=js2-async-iteration
? Quale dichiarazione può fare sia `await` sia `yield`?
- `function* gen()`
- `async function gen()`
+ `async function* gen()`
- `function gen*()`
> `async function*` dichiara un generatore asincrono: restituisce un iterabile asincrono utilizzabile con `for await`.
```

```quiz id=js2-aiter-q3 type=truefalse skill=js2-async-iteration
? Uscire con break da un ciclo `for await` su un generatore asincrono impedisce al generatore di produrre altri valori.
= true
> `break` chiama il `return()` del generatore, che quindi termina e non scarica altre pagine.
```

```exercise
js2-ex-paginate
```

> [!SUMMARY]
> - `for await…of` consuma iterabili asincroni, un valore atteso alla volta.
> - `async function*` può fare `await` e `yield`; `yield*` inoltra un intero iterabile.
> - I generatori asincroni nascondono la paginazione e restano pigri: fermarsi prima ferma anche gli scaricamenti.
