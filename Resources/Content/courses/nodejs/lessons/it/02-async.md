## Un thread, molti compiti

Node esegue il tuo JavaScript su un solo thread. Le operazioni lente — disco, rete, timer — vengono affidate al sistema, e le loro **callback** vengono accodate quando terminano. L'**event loop** continua a prendere la callback successiva. Poiché nulla blocca, un solo processo Node può servire migliaia di connessioni.

L'ordine di esecuzione è preciso: prima tutto il codice sincrono, poi i **microtask** (callback delle promise, `queueMicrotask`), poi i **macrotask** come i timer.

```js
console.log("1 sync start");
setTimeout(() => console.log("5 timeout"), 0);
Promise.resolve().then(() => console.log("3 microtask"));
queueMicrotask(() => console.log("4 another microtask"));
console.log("2 sync end");
```

## async / await

Una funzione `async` restituisce sempre una promise. Al suo interno, `await` mette in pausa quella funzione (non l'intero programma) finché una promise non si conclude. Gli errori diventano eccezioni che catturi con `try`/`catch`:

```js
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

async function fetchScore(player) {
  await sleep(50 + player.length * 10);           // simulate a slow lookup
  if (player === "mallory") throw new Error(`no score for ${player}`);
  return { player, score: player.length * 7 };
}

async function main() {
  console.time("sequential");
  for (const p of ["ada", "linus"]) console.log(await fetchScore(p));
  console.timeEnd("sequential");

  const started = Date.now();
  const results = await Promise.all(["ada", "linus", "grace"].map(fetchScore));   // concurrent
  console.log(results.map(r => r.score), "concurrent took <", Date.now() - started + 20, "ms");

  const settled = await Promise.allSettled(["ada", "mallory"].map(fetchScore));
  console.log(settled.map(s => s.status));

  try {
    await fetchScore("mallory");
  } catch (error) {
    console.log("caught:", error.message);
  }
}

main();
```

- `Promise.all` le aspetta tutte e viene rifiutata appena una fallisce.
- `Promise.allSettled` le aspetta tutte e riporta ogni esito.
- `Promise.race` / `Promise.any` si risolvono con la prima che termina / la prima che riesce.

> [!WARNING] Non bloccare il loop
> Un lungo ciclo sincrono (per esempio calcolare l'hash di un file enorme in JS puro) congela ogni richiesta finché non termina. Dividi il lavoro, usa gli stream o spostalo in un worker thread.

```quiz id=node-async-q1 type=predict skill=node-async lang=javascript
? Che cosa stampa?
~~~
setTimeout(() => console.log("C"), 0);
Promise.resolve().then(() => console.log("B"));
console.log("A");
(async () => {
  console.log("D");
  await null;
  console.log("E");
})();
~~~
= A
= D
= B
= E
= C
> Prima il codice sincrono (A, D); poi i microtask in ordine (B, poi la continuazione dopo await: E); il timer (C) per ultimo.
```

```quiz id=node-async-q2 type=single skill=node-async
? Tre richieste indipendenti richiedono 100 ms ciascuna. Quanto ci mette circa `await Promise.all([r1(), r2(), r3()])`?
+ Circa 100 ms
- Circa 300 ms
- Circa 33 ms
> Vengono eseguite in modo concorrente, quindi il totale è circa quello della più lenta.
```

```exercise
node-ex-retry
```

> [!SUMMARY]
> - Codice sincrono → microtask → timer: l'ordine dell'event loop è prevedibile.
> - `async`/`await` fa leggere il codice asincrono dall'alto in basso; cattura gli errori con try/catch.
> - Usa `Promise.all` per la concorrenza, `allSettled` quando un fallimento parziale va bene.
