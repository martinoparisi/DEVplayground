## In sequenza o in parallelo

`await` dentro un ciclo esegue i compiti **uno dopo l'altro**. Quando i compiti non dipendono l'uno dall'altro, avviali tutti e aspettali tutti con `Promise.all` — il tempo totale diventa quello del compito più lento, non la somma:

```javascript
const sleep = ms => new Promise(r => setTimeout(r, ms));
const fetchPrice = async (item, ms) => { await sleep(ms); return { item, price: item.length * 1.5 }; };

async function main() {
  let start = Date.now();
  for (const item of ["tea", "cake", "pie"]) await fetchPrice(item, 60);
  console.log("sequential ≥ 180 ms:", Date.now() - start >= 170);

  start = Date.now();
  const prices = await Promise.all(["tea", "cake", "pie"].map(item => fetchPrice(item, 60)));
  console.log("parallel < 150 ms:", Date.now() - start < 150);
  console.log(prices.map(p => `${p.item}=${p.price}`).join(", "));
}
main();
```

`Promise.all` mantiene i risultati **nell'ordine dell'input**, in qualunque ordine terminino.

## Quando uno fallisce

`Promise.all` viene rifiutata appena **una qualsiasi** promise viene rifiutata. Quando vuoi ogni esito — successi e fallimenti — usa `Promise.allSettled`:

```javascript
const check = async url => {
  if (url.includes("down")) throw new Error(`${url} is unreachable`);
  return `${url} ok`;
};

async function main() {
  const urls = ["api.example", "down.example", "cdn.example"];
  try {
    await Promise.all(urls.map(check));
  } catch (err) {
    console.log("all failed fast:", err.message);
  }

  const results = await Promise.allSettled(urls.map(check));
  for (const r of results) {
    console.log(r.status, r.status === "fulfilled" ? r.value : r.reason.message);
  }
}
main();
```

## race e any

`Promise.race` si risolve come la **prima** promise che si conclude (successo o fallimento); `Promise.any` si risolve con il primo **successo** e viene rifiutata solo se falliscono tutte (con un `AggregateError`):

```javascript
const delay = (ms, value, fail = false) =>
  new Promise((resolve, reject) => setTimeout(() => (fail ? reject(new Error(value)) : resolve(value)), ms));

async function main() {
  console.log(await Promise.race([delay(50, "slow"), delay(10, "fast")]));
  console.log(await Promise.any([delay(10, "mirror A down", true), delay(30, "mirror B")]));
  try {
    await Promise.any([delay(5, "x", true), delay(5, "y", true)]);
  } catch (err) {
    console.log(err.constructor.name, err.errors.length);
  }
}
main();
```

## Timeout

`race` rende facili i timeout: metti in gara il lavoro vero contro una promise che viene rifiutata dopo un ritardo. Ricorda di cancellare il timer quando vince il lavoro, così non tiene in vita il programma:

```javascript
function withTimeout(promise, ms) {
  let timer;
  const timeout = new Promise((_, reject) => {
    timer = setTimeout(() => reject(new Error(`timed out after ${ms} ms`)), ms);
  });
  return Promise.race([promise, timeout]).finally(() => clearTimeout(timer));
}

const slow = new Promise(r => setTimeout(() => r("done"), 200));
withTimeout(slow, 50).then(console.log, err => console.log(err.message));
withTimeout(Promise.resolve("instant"), 50).then(console.log);
```

```quiz id=js2-prom-q1 type=single skill=js2-promises
? Carichi 10 profili utente indipendenti e vuoi mostrare quelli caricati anche se alcuni falliscono. Quale combinatore?
- `Promise.all`
+ `Promise.allSettled`
- `Promise.race`
- Un ciclo `for` con `await`
> `allSettled` aspetta ogni promise e ti dice quali sono riuscite e quali no; `all` verrebbe rifiutata al primo fallimento.
```

```quiz id=js2-prom-q2 type=predict skill=js2-promises
? Che cosa stampa?
~~~
const later = (ms, v) => new Promise(r => setTimeout(() => r(v), ms));
Promise.all([later(30, "a"), later(10, "b"), "c"]).then(v => console.log(v.join("")));
~~~
= abc
> I risultati mantengono l'ordine dell'input indipendentemente dall'ordine di completamento, e i valori semplici vengono trattati come promise già risolte.
```

```quiz id=js2-prom-q3 type=truefalse skill=js2-promises
? `Promise.any` viene rifiutata appena la prima promise viene rifiutata.
= false
> `any` aspetta il primo **successo**; viene rifiutata solo quando sono state rifiutate tutte le promise, con un `AggregateError`.
```

```exercise
js2-ex-settled
```

> [!SUMMARY]
> - Compiti indipendenti: avviali insieme e `await Promise.all(...)`; i risultati mantengono l'ordine dell'input.
> - `allSettled` riporta ogni esito; `race` segue la prima che si conclude; `any` il primo successo.
> - Timeout: metti in gara il lavoro contro un timer che rifiuta, e poi cancella il timer.
