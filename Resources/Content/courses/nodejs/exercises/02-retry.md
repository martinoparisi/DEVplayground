---
id: node-ex-retry
title: Retry with backoff
kind: write
difficulty: intermediate
runtime: node
lesson: node-async
skills: node-async
---
## Description
Write `async function retry(task, attempts, delayMs)` that calls the async function `task()` until it succeeds, at most `attempts` times. After each failure wait `delayMs * 2 ** (n - 1)` milliseconds (n = number of failures so far) before trying again. Return the successful result, or throw the **last** error when all attempts fail.

The tests call `retry` after your code.

## Objective
Combine async/await, try/catch and timers.

## Starter
```javascript
async function retry(task, attempts, delayMs) {
  return task();
}
```

## Solution
```javascript
const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

async function retry(task, attempts, delayMs) {
  let lastError;
  for (let n = 1; n <= attempts; n++) {
    try {
      return await task();
    } catch (error) {
      lastError = error;
      if (n < attempts) await sleep(delayMs * 2 ** (n - 1));
    }
  }
  throw lastError;
}
```

## Explanation
`return await task()` inside `try` is essential: without `await`, a rejected promise would escape the `catch`. The delay doubles after each failure (exponential backoff), and there's no pointless wait after the final attempt.

## Hints
1. Loop `for (let n = 1; n <= attempts; n++)` with `try { return await task(); }`.
2. Remember the error in `catch` and sleep with a promise around `setTimeout`.
3. After the loop, `throw lastError`.

## Tests
```test name="Succeeds on the third try"
@@append
let calls = 0;
const started = Date.now();
const flaky = async () => { calls++; if (calls < 3) throw new Error("fail " + calls); return "ok"; };
retry(flaky, 5, 20).then(result => console.log(result, calls, Date.now() - started >= 60));
@@expect
ok 3 true
```
```test name="Gives up with the last error"
@@append
let tries = 0;
retry(async () => { tries++; throw new Error("boom " + tries); }, 3, 1)
  .then(() => console.log("unexpected"))
  .catch(error => console.log(error.message, tries));
@@expect
boom 3 3
```
