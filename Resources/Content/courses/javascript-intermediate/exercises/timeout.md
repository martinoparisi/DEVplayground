---
id: js2-ex-timeout
title: sleep and withTimeout
kind: write
difficulty: intermediate
runtime: node
lesson: js2-event-loop
skills: js2-event-loop, js2-promises
---
## Description
Write:

- `sleep(ms)` → a promise that resolves after `ms` milliseconds;
- `class TimeoutError extends Error` with `name` `"TimeoutError"`;
- `withTimeout(promise, ms)` → resolves or rejects like `promise` if it settles within `ms`, otherwise rejects with `new TimeoutError("timed out after <ms> ms")`. When the promise wins, the timer must be **cleared** so it doesn't keep the program running.

## Objective
Wrap timers in promises and race tasks against a deadline.

## Checks
- require `clearTimeout` Clear the timer when the promise settles first.

## Starter
```javascript
function sleep(ms) {}

class TimeoutError extends Error {}

function withTimeout(promise, ms) {
  return promise;
}
```

## Solution
```javascript
function sleep(ms) {
  return new Promise(resolve => setTimeout(resolve, ms));
}

class TimeoutError extends Error {
  name = "TimeoutError";
}

function withTimeout(promise, ms) {
  let timer;
  const deadline = new Promise((_, reject) => {
    timer = setTimeout(() => reject(new TimeoutError(`timed out after ${ms} ms`)), ms);
  });
  return Promise.race([promise, deadline]).finally(() => clearTimeout(timer));
}
```

## Explanation
`Promise.race` settles with whichever promise settles first: the real work or the deadline that rejects. `finally` runs in both cases and clears the timer — otherwise a pending timeout keeps Node's event loop (and your program) alive until it fires.

## Hints
1. `new Promise(resolve => setTimeout(resolve, ms))`.
2. Create a deadline promise that rejects with a `TimeoutError` in a `setTimeout`, keeping the timer id.
3. `Promise.race([promise, deadline]).finally(() => clearTimeout(timer))`.

## Tests
```test name="Resolves, times out"
@@append
(async () => {
  const start = Date.now();
  await sleep(30);
  console.log(Date.now() - start >= 25);
  console.log(await withTimeout(sleep(10).then(() => "fast"), 300));
  try {
    await withTimeout(sleep(200), 20);
  } catch (err) {
    console.log(err instanceof TimeoutError, err.name, err.message);
  }
})();
@@expect
true
fast
true TimeoutError timed out after 20 ms
```
```test name="Errors pass through"
@@append
withTimeout(Promise.reject(new Error("broken")), 100).catch(err => console.log(err.message, err instanceof TimeoutError));
@@expect
broken false
```
```test name="The timer is cleared" hidden
@@append
(async () => {
  await withTimeout(Promise.resolve(1), 5000);
  console.log(process.getActiveResourcesInfo().includes("Timeout"));
})();
@@expect
false
```
