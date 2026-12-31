## Errors with meaning

`throw new Error("...")` works, but callers can only inspect the message — fragile. Subclass `Error` to give each kind of failure its own type and extra data:

```javascript
class ValidationError extends Error {
  constructor(field, message) {
    super(`${field}: ${message}`);
    this.name = "ValidationError";
    this.field = field;
  }
}

class NotFoundError extends Error {
  name = "NotFoundError";
}

function findUser(id) {
  if (!Number.isInteger(id)) throw new ValidationError("id", "must be an integer");
  throw new NotFoundError(`no user ${id}`);
}

for (const id of ["7", 7]) {
  try {
    findUser(id);
  } catch (err) {
    if (err instanceof ValidationError) console.log("bad input on", err.field, "-", err.message);
    else if (err instanceof NotFoundError) console.log(err.name, err.message);
    else throw err;
  }
}
```

The `else throw err` re-throws what you don't know how to handle — never swallow unexpected errors.

## Keeping the cause

When a low-level failure becomes a higher-level one, pass the original as `cause`. Logs then show the whole story:

```javascript
function loadSettings(text) {
  try {
    return JSON.parse(text);
  } catch (err) {
    throw new Error("settings file is corrupted", { cause: err });
  }
}

try {
  loadSettings("{ theme: dark }");
} catch (err) {
  console.log(err.message, "| cause:", err.cause.name);
}
```

## finally

`finally` runs whether the `try` succeeded, threw, or returned — the place for clean-up:

```javascript
function withLock(fn) {
  console.log("lock");
  try {
    return fn();
  } finally {
    console.log("unlock");
  }
}

console.log(withLock(() => "result"));
try {
  withLock(() => { throw new Error("boom"); });
} catch (err) {
  console.log("caught", err.message);
}
```

```quiz id=js2-err-q1 type=predict skill=js2-errors
? What does this print?
~~~
function f() {
  try {
    return "try";
  } finally {
    console.log("finally");
  }
}
console.log(f());
~~~
= finally
= try
> `finally` runs before the function actually returns, so its log appears first; the returned value is still "try".
```

## Testing with node:assert

Node ships an assertion module. Each assertion throws an `AssertionError` with a clear message when it fails — a tiny but real test harness:

```javascript
const assert = require("node:assert/strict");

function slugify(title) {
  return title.trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-|-$/g, "");
}

const cases = [
  ["Hello World", "hello-world"],
  ["  Trim me  ", "trim-me"],
  ["C++ & Rust!", "c-rust"],
];
for (const [input, expected] of cases) {
  assert.equal(slugify(input), expected);
}
assert.deepEqual(cases.map(([i]) => slugify(i)).length, 3);
assert.throws(() => slugify(null), TypeError);
console.log("all", cases.length + 1, "checks passed");

try {
  assert.equal(slugify("A B"), "a_b");
} catch (err) {
  console.log(err.name, "-", err.code);
}
```

`deepEqual` compares structure instead of identity; `throws` checks that a function throws (optionally a specific error class). For bigger suites, `node:test` adds test functions, grouping and a runner.

```quiz id=js2-err-q2 type=single skill=js2-errors
? How should a caller detect a `ValidationError`?
- `err.message.includes("Validation")`
+ `err instanceof ValidationError`
- `typeof err === "ValidationError"`
- `err == ValidationError`
> `instanceof` checks the class (and subclasses) and doesn't break when messages change.
```

```quiz id=js2-err-q3 type=truefalse skill=js2-errors
? `assert.equal({a: 1}, {a: 1})` passes with `node:assert/strict`.
= false
> `equal` compares with `===`, and two different objects are never identical. Use `assert.deepEqual` to compare structure.
```

```exercise
js2-ex-order
```

> [!SUMMARY]
> - Subclass `Error` (set `name`, add fields) and check with `instanceof`; re-throw what you can't handle.
> - `new Error(message, { cause })` keeps the original failure.
> - `finally` always runs — use it for clean-up.
> - `node:assert/strict`: `equal`, `deepEqual`, `throws` make quick, real tests.
