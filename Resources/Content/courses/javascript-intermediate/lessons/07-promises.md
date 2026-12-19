## Sequential vs parallel

`await` inside a loop runs tasks **one after another**. When tasks don't depend on each other, start them all and wait for all of them with `Promise.all` — the total time becomes that of the slowest task, not the sum:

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

`Promise.all` keeps the results **in the order of the input**, whatever order they finish in.

## When one fails

`Promise.all` rejects as soon as **any** promise rejects. When you want every outcome — successes and failures — use `Promise.allSettled`:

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

## race and any

`Promise.race` settles like the **first** promise to settle (success or failure); `Promise.any` resolves with the first **success** and rejects only if all fail (with an `AggregateError`):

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

## Timeouts

`race` makes timeouts easy: race the real work against a promise that rejects after a delay. Remember to clear the timer when the work wins, so it doesn't keep the program alive:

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
? You load 10 independent user profiles and want to show the ones that loaded even if some fail. Which combinator?
- `Promise.all`
+ `Promise.allSettled`
- `Promise.race`
- A `for` loop with `await`
> `allSettled` waits for every promise and tells you which succeeded and which failed; `all` would reject on the first failure.
```

```quiz id=js2-prom-q2 type=predict skill=js2-promises
? What does this print?
~~~
const later = (ms, v) => new Promise(r => setTimeout(() => r(v), ms));
Promise.all([later(30, "a"), later(10, "b"), "c"]).then(v => console.log(v.join("")));
~~~
= abc
> Results keep the input order regardless of completion order, and plain values are treated as already-resolved promises.
```

```quiz id=js2-prom-q3 type=truefalse skill=js2-promises
? `Promise.any` rejects as soon as the first promise rejects.
= false
> `any` waits for the first **success**; it rejects only when every promise has rejected, with an `AggregateError`.
```

```exercise
js2-ex-settled
```

> [!SUMMARY]
> - Independent tasks: start them together and `await Promise.all(...)`; results keep input order.
> - `allSettled` reports every outcome; `race` follows the first to settle; `any` the first success.
> - Timeouts: race the work against a rejecting timer, and clear the timer afterwards.
