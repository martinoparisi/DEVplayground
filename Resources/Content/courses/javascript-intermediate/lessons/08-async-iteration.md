## Data that arrives over time

Some data comes in pieces: pages of an API, lines of a big file, messages from a socket. An **async iterable** produces its values one at a time, each one possibly after waiting. You consume it with `for await…of`:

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

An `async function*` combines both worlds: it can `await` and it can `yield`.

## Paginated APIs

A typical use: hide pagination behind a simple loop. The consumer sees one item at a time and never deals with page numbers:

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

`yield*` yields every item of an iterable. Thanks to laziness, the `break` stops the loop **before** the third page is requested.

```quiz id=js2-aiter-q1 type=predict skill=js2-async-iteration
? What does this print?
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
> `for await` receives 1, 2 and 3 in turn from the async generator.
```

## Collecting and transforming

Array helpers don't work directly on async iterables, but small async generators do the same job lazily:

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
? Which declaration can both `await` and `yield`?
- `function* gen()`
- `async function gen()`
+ `async function* gen()`
- `function gen*()`
> `async function*` declares an async generator: it returns an async iterable usable with `for await`.
```

```quiz id=js2-aiter-q3 type=truefalse skill=js2-async-iteration
? Breaking out of a `for await` loop over an async generator stops the generator from producing more values.
= true
> `break` calls the generator's `return()`, so it finishes and doesn't fetch further pages.
```

```exercise
js2-ex-paginate
```

> [!SUMMARY]
> - `for await…of` consumes async iterables, one awaited value at a time.
> - `async function*` can `await` and `yield`; `yield*` forwards a whole iterable.
> - Async generators hide pagination and stay lazy: stopping early stops the fetching.
