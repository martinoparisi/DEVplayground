---
id: js2-ex-settled
title: Loading many things at once
kind: write
difficulty: intermediate
runtime: node
lesson: js2-promises
skills: js2-promises
---
## Description
Write two async functions:

- `loadAll(ids, fetchUser)` calls `fetchUser(id)` for every id **in parallel** and returns `{ users, failed }`: the names of the users that loaded (in the order of `ids`) and the ids whose request failed;
- `fastest(mirrors, ping)` calls `ping(mirror)` for all mirrors at once and returns the first mirror whose ping **succeeds**, or `"none"` when all fail.

## Objective
Choose the right promise combinator for each job.

## Checks
- require `allSettled` Collect every outcome with `Promise.allSettled`.
- require `Promise\.any` Use `Promise.any` for the first success.

## Starter
```javascript
async function loadAll(ids, fetchUser) {
  const users = [];
  for (const id of ids) {
    users.push((await fetchUser(id)).name);
  }
  return { users, failed: [] };
}

async function fastest(mirrors, ping) {
  return mirrors[0];
}
```

## Solution
```javascript
async function loadAll(ids, fetchUser) {
  const results = await Promise.allSettled(ids.map(id => fetchUser(id)));
  const users = [];
  const failed = [];
  results.forEach((result, i) => {
    if (result.status === "fulfilled") users.push(result.value.name);
    else failed.push(ids[i]);
  });
  return { users, failed };
}

async function fastest(mirrors, ping) {
  try {
    return await Promise.any(mirrors.map(async mirror => {
      await ping(mirror);
      return mirror;
    }));
  } catch {
    return "none";
  }
}
```

## Explanation
`map` starts every request immediately; `allSettled` waits for all of them and keeps the input order, so the index tells which id each result belongs to. `Promise.any` resolves with the first success and only rejects (with an `AggregateError`) when every ping failed — exactly the "none" case.

## Hints
1. `await Promise.allSettled(ids.map(id => fetchUser(id)))`, then check `result.status` for each index.
2. Wrap each ping in an async function that returns the mirror name when the ping succeeds.
3. `Promise.any` rejects only if all fail: catch that and return `"none"`.

## Tests
```test name="Parallel load with failures"
@@append
const sleep = ms => new Promise(r => setTimeout(r, ms));
const fetchUser = async id => { await sleep(100 - id * 15); if (id % 2 === 0) throw new Error("not found"); return { name: "user" + id }; };
const start = Date.now();
loadAll([1, 2, 3, 4, 5], fetchUser).then(result => console.log(JSON.stringify(result), Date.now() - start < 200));
@@expect
{"users":["user1","user3","user5"],"failed":[2,4]} true
```
```test name="First successful mirror"
@@append
const sleep = ms => new Promise(r => setTimeout(r, ms));
const ping = async mirror => { const [name, ms, ok] = mirror.split(":"); await sleep(Number(ms)); if (ok !== "up") throw new Error(name + " down"); };
(async () => {
  console.log(await fastest(["eu:40:up", "us:5:down", "asia:20:up"], ping));
  console.log(await fastest(["a:5:down", "b:1:down"], ping));
})();
@@expect
asia:20:up
none
```
