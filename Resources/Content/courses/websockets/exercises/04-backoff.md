---
id: ws-ex-backoff
title: Reconnect with backoff
kind: write
difficulty: intermediate
runtime: node
lesson: ws-production
skills: ws-production
---
## Description
Write `async function connectWithRetry(connect, { retries, base, max, random = Math.random, sleep })`:

- call `connect()` (an async function that resolves with a connection or rejects);
- on failure, wait `delay(attempt)` using the provided `sleep(ms)` and try again, up to `retries` retries (so at most `retries + 1` attempts);
- `delay(attempt)` = equal jitter: `exp = min(max, base * 2 ** attempt)`, delay = `round(exp / 2 + random() * exp / 2)`, with `attempt` starting at 0;
- resolve with the connection, or reject with `Error("gave up after N attempts")`.

## Objective
Implement exponential backoff with jitter, testably (injected randomness and sleep).

## Starter
```javascript
async function connectWithRetry(connect, options) {
  return connect();
}
```

## Solution
```javascript
async function connectWithRetry(connect, { retries, base, max, random = Math.random, sleep }) {
  for (let attempt = 0; ; attempt++) {
    try {
      return await connect();
    } catch (error) {
      if (attempt >= retries) throw new Error(`gave up after ${attempt + 1} attempts`);
      const exp = Math.min(max, base * 2 ** attempt);
      await sleep(Math.round(exp / 2 + random() * exp / 2));
    }
  }
}
```

## Explanation
Injecting `sleep` and `random` makes the timing logic deterministic in tests while real code passes a timer-based sleep and `Math.random`. The cap (`max`) keeps delays bounded however long the outage lasts.

## Hints
1. Loop over attempts with `try { return await connect(); }`.
2. Stop when `attempt >= retries` and throw the summary error.
3. Compute the capped exponential delay, add jitter, `await sleep(delay)`.

## Tests
```test name="Succeeds after failures"
@@append
const delays = [];
let calls = 0;
const connection = await connectWithRetry(async () => { if (++calls < 4) throw new Error("down"); return "socket"; },
  { retries: 5, base: 100, max: 1000, random: () => 0.5, sleep: async ms => { delays.push(ms); } });
console.log(connection, calls, delays.join(","));
@@expect
socket 4 75,150,300
```
```test name="Gives up and caps delays"
@@append
const delays = [];
try {
  await connectWithRetry(async () => { throw new Error("down"); }, { retries: 6, base: 100, max: 1000, random: () => 1, sleep: async ms => { delays.push(ms); } });
} catch (e) { console.log(e.message); }
console.log(delays.join(","));
@@expect
gave up after 7 attempts
100,200,400,800,1000,1000
```
