## Why asynchronous code

Some operations take time: a network request, reading a file, a timer. JavaScript runs your code on **one thread**. If it simply waited for a 2-second request, the whole page would freeze. Instead, it **starts** the operation, keeps running other code, and handles the result later. This is asynchronous programming.

## The event loop in one example

```javascript
console.log("1: start");
setTimeout(() => console.log("3: timer callback"), 0);
console.log("2: end of script");
```

Even with a delay of 0 ms the callback runs **after** the current script finishes. `setTimeout` registers the callback; the **event loop** runs it once the call stack is empty. Asynchronous callbacks always wait for the currently running code to finish.

## Promises

A **promise** represents a value that will be available later. It is *pending*, then either *fulfilled* with a value or *rejected* with an error. `then` registers what to do with the value; `catch` handles errors:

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

"requested…" prints first: the promise settles later.

## async and await

`async`/`await` lets you write the same thing as straight-line code. Inside an `async` function, `await promise` pauses **that function** until the promise settles, then gives back its value — without blocking anything else.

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

An `async` function always returns a promise.

## Errors with try/catch

Rejected promises become exceptions at the `await`, so you handle them with ordinary `try`/`catch`:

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

## Running tasks in parallel

Sequential `await`s add up their waiting times. Independent tasks can start together and be awaited with `Promise.all`:

```javascript
const delay = (ms, value) => new Promise((resolve) => setTimeout(() => resolve(value), ms));

async function main() {
  const started = Date.now();
  const [a, b] = await Promise.all([delay(200, "A"), delay(200, "B")]);
  console.log(a, b, Date.now() - started < 350 ? "in parallel" : "sequential");
}
main();
```

> [!MISTAKE] Forgetting await
> `const user = fetchUser();` gives you a **promise**, not the user. `user.name` is then `undefined`. If a value looks like `Promise { <pending> }`, an `await` is missing.

```quiz id=js-async-q1 type=predict skill=js-async
? What does this print?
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
> Synchronous code runs first (A, D). Promise callbacks (microtasks) run before timer callbacks, so C comes before B.
```

```quiz id=js-async-q2 type=single skill=js-async
? What does an `async` function return?
- Its return value directly
+ A promise of its return value
- `undefined`
> Callers must `await` it (or use `.then`) to get the value.
```

```quiz id=js-async-q3 type=truefalse skill=js-async
? `await` blocks the whole program until the promise settles.
= false
> It suspends only the async function it appears in; other code and events keep running.
```

```exercise
js-ex-async-order
```

> [!SUMMARY]
> - JavaScript is single-threaded; slow work is asynchronous and handled by the event loop.
> - Promises represent future values; `then`/`catch` consume them.
> - `async`/`await` makes asynchronous code read top to bottom; use `try`/`catch` for errors.
> - `Promise.all` runs independent tasks concurrently.
