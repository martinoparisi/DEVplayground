---
id: el-ex-ipc-router
title: A validating IPC router
kind: write
difficulty: intermediate
runtime: node
lesson: el-ipc
skills: el-ipc
---
## Description
Write `createRouter()` returning `{ handle(channel, schema, fn), invoke(channel, payload) }`:

- `schema` maps field names to expected `typeof` strings (e.g. `{ title: "string", done: "boolean" }`); every field is required and **no extra fields** are allowed;
- `invoke` resolves to `{ ok: true, result }` with the handler's (possibly async) return value;
- an unknown channel → `{ ok: false, error: "unknown channel <name>" }`;
- a payload that isn't a plain object or doesn't match the schema → `{ ok: false, error: "invalid payload" }`;
- a handler that throws → `{ ok: false, error: <message> }`.

## Objective
Treat renderer messages as untrusted input and validate them in the main process.

## Starter
```javascript
function createRouter() {
  const handlers = {};
  return {
    handle(channel, schema, fn) { handlers[channel] = fn; },
    async invoke(channel, payload) { return { ok: true, result: await handlers[channel](payload) }; },
  };
}
```

## Solution
```javascript
function createRouter() {
  const handlers = new Map();

  const matches = (schema, payload) => {
    if (payload === null || typeof payload !== "object" || Array.isArray(payload)) return false;
    const keys = Object.keys(payload);
    if (keys.length !== Object.keys(schema).length) return false;
    return keys.every(key => key in schema && typeof payload[key] === schema[key]);
  };

  return {
    handle(channel, schema, fn) {
      handlers.set(channel, { schema, fn });
    },
    async invoke(channel, payload) {
      const entry = handlers.get(channel);
      if (!entry) return { ok: false, error: `unknown channel ${channel}` };
      if (!matches(entry.schema, payload)) return { ok: false, error: "invalid payload" };
      try {
        return { ok: true, result: await entry.fn(payload) };
      } catch (error) {
        return { ok: false, error: error.message };
      }
    },
  };
}
```

## Explanation
A `Map` (instead of a plain object) avoids prototype keys like `__proto__` being treated as channels. Validation checks the type of every field and rejects extra ones, so a compromised renderer can't smuggle unexpected options to the handler.

## Hints
1. Store `{ schema, fn }` per channel in a `Map`.
2. Validate: plain object, same number of keys as the schema, each key in the schema with the right `typeof`.
3. Wrap the handler call in try/catch and `await` it.

## Tests
```test name="Routing and validation"
@@append
const router = createRouter();
const todos = [];
router.handle("todos:add", { title: "string", done: "boolean" }, async ({ title, done }) => { todos.push({ title, done }); return todos.length; });
router.handle("todos:fail", {}, () => { throw new Error("disk full"); });
const show = async (...args) => console.log(JSON.stringify(await router.invoke(...args)));
await show("todos:add", { title: "Write tests", done: false });
await show("todos:add", { title: "Hack", done: false, path: "/etc" });
await show("todos:add", { title: 1, done: false });
await show("todos:add", ["nope"]);
await show("todos:fail", {});
await show("__proto__", {});
@@expect
{"ok":true,"result":1}
{"ok":false,"error":"invalid payload"}
{"ok":false,"error":"invalid payload"}
{"ok":false,"error":"invalid payload"}
{"ok":false,"error":"disk full"}
{"ok":false,"error":"unknown channel __proto__"}
```
