---
id: js2-ex-config
title: Merging configuration safely
kind: write
difficulty: intermediate
runtime: node
lesson: js2-destructuring
skills: js2-syntax
---
## Description
Complete three functions:

- `resolveConfig(user = {})` returns a **new** object: `DEFAULTS` overridden by `user`, including the nested `server` object (a user value for `server.compression` must not drop the default `server.timeoutMs`). Values such as `0`, `false` or `""` given by the user must be kept. `DEFAULTS` itself must never change.
- `describe(config)` uses destructuring to return `https://api.example:8080 (retries 0, timeout 5000 ms)` — `http` when `ssl` is false.
- `cityOf(user)` returns `user.address.city`, or `"unknown"` when anything along the way is missing (even when `user` is `null`).

## Objective
Use spread, destructuring, optional chaining and nullish coalescing.

## Checks
- require `\?\.` Read nested values with optional chaining.
- forbid `\|\|` Use `??` instead of `||` for fallbacks: `||` replaces legitimate values like 0.

## Starter
```javascript
const DEFAULTS = {
  host: "localhost",
  port: 8080,
  ssl: false,
  retries: 3,
  server: { timeoutMs: 5000, compression: true },
};

function resolveConfig(user = {}) {
  return DEFAULTS;
}

function describe(config) {
  return "";
}

function cityOf(user) {
  return user.address.city;
}
```

## Solution
```javascript
const DEFAULTS = {
  host: "localhost",
  port: 8080,
  ssl: false,
  retries: 3,
  server: { timeoutMs: 5000, compression: true },
};

function resolveConfig(user = {}) {
  return {
    ...DEFAULTS,
    ...user,
    server: { ...DEFAULTS.server, ...user.server },
  };
}

function describe({ host, port, ssl, retries, server: { timeoutMs } }) {
  return `${ssl ? "https" : "http"}://${host}:${port} (retries ${retries}, timeout ${timeoutMs} ms)`;
}

function cityOf(user) {
  return user?.address?.city ?? "unknown";
}
```

## Explanation
Spreading `DEFAULTS` then `user` lets user values win, and the nested `server` needs its own merge because spread is shallow. Spread always builds new objects, so `DEFAULTS` is never touched. Nested destructuring in the parameter list pulls `timeoutMs` straight out of `server`, and `?.` with `??` turns any missing link into `"unknown"`.

## Hints
1. `{ ...DEFAULTS, ...user, server: { ...DEFAULTS.server, ...user.server } }` — spreading `undefined` is allowed.
2. Destructure in the parameters: `function describe({ host, port, ssl, retries, server: { timeoutMs } })`.
3. `user?.address?.city ?? "unknown"`.

## Tests
```test name="Merging keeps 0 and false"
@@append
console.log(JSON.stringify(resolveConfig({ port: 0, server: { compression: false } })));
@@expect
{"host":"localhost","port":0,"ssl":false,"retries":3,"server":{"timeoutMs":5000,"compression":false}}
```
```test name="describe and cityOf"
@@append
console.log(describe(resolveConfig({ host: "api.example", ssl: true, retries: 0 })));
console.log(describe(resolveConfig()));
console.log(cityOf({}), cityOf({ address: { city: "Turin" } }), cityOf(null));
@@expect
https://api.example:8080 (retries 0, timeout 5000 ms)
http://localhost:8080 (retries 3, timeout 5000 ms)
unknown Turin unknown
```
```test name="Defaults never change" hidden
@@append
resolveConfig({ server: { timeoutMs: 1 }, host: "x" });
console.log(DEFAULTS.server.timeoutMs, DEFAULTS.host, resolveConfig() !== DEFAULTS);
@@expect
5000 localhost true
```
