---
id: js2-ex-paginate
title: Lazy pagination
kind: write
difficulty: advanced
runtime: node
lesson: js2-async-iteration
skills: js2-async-iteration
---
## Description
An API returns pages like `{ items: [...], next: 2 }` from `fetchPage(cursor)`; the first cursor is `0` and `next` is `null` on the last page. Write:

- `async function* paginate(fetchPage)` that yields every item of every page, in order;
- `async function firstMatching(source, predicate, limit)` that collects up to `limit` items of an async iterable for which `predicate` is true and **stops as soon as it has enough** — so no unnecessary pages are fetched.

## Objective
Write an async generator and consume it lazily.

## Checks
- require `async function\*` `paginate` must be an async generator.

## Starter
```javascript
async function* paginate(fetchPage) {}

async function firstMatching(source, predicate, limit) {
  return [];
}
```

## Solution
```javascript
async function* paginate(fetchPage) {
  let cursor = 0;
  while (cursor !== null) {
    const { items, next } = await fetchPage(cursor);
    yield* items;
    cursor = next;
  }
}

async function firstMatching(source, predicate, limit) {
  const found = [];
  if (limit <= 0) return found;
  for await (const item of source) {
    if (predicate(item)) {
      found.push(item);
      if (found.length === limit) break;
    }
  }
  return found;
}
```

## Explanation
The generator requests a page only when its consumer asks for more items than it has yielded so far. `break` in the `for await` loop closes the generator, so the loop that follows `next` never runs again and later pages are never fetched.

## Hints
1. Loop `while (cursor !== null)`: `await fetchPage(cursor)`, `yield* items`, `cursor = next`.
2. `for await (const item of source)` in `firstMatching`; push matching items.
3. `break` as soon as you have `limit` items — that's what stops the fetching.

## Tests
```test name="All items, in order"
@@append
const pages = [[1, 2, 3], [4, 5], [], [6]];
let fetched = 0;
const fetchPage = async cursor => { fetched++; await new Promise(r => setTimeout(r, 2)); return { items: pages[cursor], next: cursor + 1 < pages.length ? cursor + 1 : null }; };
(async () => {
  const all = [];
  for await (const n of paginate(fetchPage)) all.push(n);
  console.log(all.join(","), fetched);
})();
@@expect
1,2,3,4,5,6 4
```
```test name="Stops early"
@@append
const pages = [[1, 2, 3], [4, 5, 6], [7, 8, 9], [10]];
const fetched = [];
const fetchPage = async cursor => { fetched.push(cursor); return { items: pages[cursor], next: cursor + 1 < pages.length ? cursor + 1 : null }; };
(async () => {
  console.log(await firstMatching(paginate(fetchPage), n => n % 2 === 0, 2), fetched);
  console.log(await firstMatching(paginate(fetchPage), n => n > 100, 1));
})();
@@expect
[ 2, 4 ] [ 0, 1 ]
[]
```
