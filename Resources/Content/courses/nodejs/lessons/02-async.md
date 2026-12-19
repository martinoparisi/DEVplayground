## One thread, many tasks

Node runs your JavaScript on a single thread. Slow operations — disk, network, timers — are handed to the system, and their **callbacks** are queued when they complete. The **event loop** keeps picking the next callback. Because nothing blocks, one Node process can serve thousands of connections.

The order of execution is precise: first all synchronous code, then **microtasks** (promise callbacks, `queueMicrotask`), then **macrotasks** such as timers.

```js
console.log("1 sync start");
setTimeout(() => console.log("5 timeout"), 0);
Promise.resolve().then(() => console.log("3 microtask"));
queueMicrotask(() => console.log("4 another microtask"));
console.log("2 sync end");
```

## async / await

An `async` function always returns a promise. Inside it, `await` pauses that function (not the whole program) until a promise settles. Errors become exceptions you catch with `try`/`catch`:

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

- `Promise.all` waits for all and rejects as soon as one fails.
- `Promise.allSettled` waits for all and reports each outcome.
- `Promise.race` / `Promise.any` resolve with the first to finish / first to succeed.

> [!WARNING] Don't block the loop
> A long synchronous loop (say, hashing a huge file in pure JS) freezes every request until it finishes. Split the work, use streams, or move it to a worker thread.

```quiz id=node-async-q1 type=predict skill=node-async lang=javascript
? What does this print?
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
> Synchronous code (A, D) runs first; then microtasks in order (B, then the continuation after await: E); the timer (C) runs last.
```

```quiz id=node-async-q2 type=single skill=node-async
? Three independent requests take 100 ms each. Roughly how long does `await Promise.all([r1(), r2(), r3()])` take?
+ About 100 ms
- About 300 ms
- About 33 ms
> They run concurrently, so the total is about the slowest one.
```

```exercise
node-ex-retry
```

> [!SUMMARY]
> - Sync code → microtasks → timers: the event loop's order is predictable.
> - `async`/`await` makes asynchronous code read top to bottom; catch errors with try/catch.
> - Use `Promise.all` for concurrency, `allSettled` when partial failure is OK.
