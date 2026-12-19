---
id: js-ex-async-order
title: Load in parallel
kind: write
difficulty: intermediate
runtime: node
lesson: js-async
skills: js-async
---
## Description
`fetchUser(id)` simulates a slow request (it resolves after 100 ms, or rejects for ids below 1). Write an **async** function `loadAll(ids)` that:

- loads every user **in parallel** (the whole call must take well under `100 ms × ids.length`),
- returns their names in the same order as `ids`,
- if any request fails, returns the string `failed: <message>` instead of throwing.

## Objective
Use `async`/`await`, `Promise.all` and `try`/`catch`.

## Starter
```javascript
function fetchUser(id) {
  return new Promise((resolve, reject) => {
    setTimeout(() => (id >= 1 ? resolve({ id, name: `user${id}` }) : reject(new Error(`bad id ${id}`))), 100);
  });
}

async function loadAll(ids) {
  // load every user in parallel and return their names
}
```

## Solution
```javascript
function fetchUser(id) {
  return new Promise((resolve, reject) => {
    setTimeout(() => (id >= 1 ? resolve({ id, name: `user${id}` }) : reject(new Error(`bad id ${id}`))), 100);
  });
}

async function loadAll(ids) {
  try {
    const users = await Promise.all(ids.map((id) => fetchUser(id)));
    return users.map((u) => u.name);
  } catch (error) {
    return `failed: ${error.message}`;
  }
}
```

## Explanation
`ids.map(fetchUser)` starts all requests immediately; `Promise.all` waits for all of them and preserves order. If one rejects, `Promise.all` rejects and the `await` throws into `catch`.

## Hints
1. Create all the promises first with `ids.map(...)`, without awaiting each one.
2. `await Promise.all(promises)` gives an array of results in order.
3. Wrap the `await` in `try`/`catch` and return `` `failed: ${error.message}` `` from the catch block.

## Tests
```test name="Names in order, in parallel"
@@append
const t = Date.now();
loadAll([3, 1, 2]).then(names => console.log(JSON.stringify(names), Date.now() - t < 250));
@@expect
["user3","user1","user2"] true
```
```test name="Failure"
@@append
loadAll([1, 0, 2]).then(console.log);
@@expect
failed: bad id 0
```
