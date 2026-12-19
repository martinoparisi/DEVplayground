## Destructuring objects

Destructuring pulls values out of objects and arrays into variables in one statement. For objects, the variable names match the property names:

```javascript
const user = { name: "Ada", role: "engineer", languages: ["JS", "Python"] };

const { name, role } = user;
console.log(name, role);

const { name: fullName, country = "unknown" } = user;
console.log(fullName, country);
```

`name: fullName` **renames** while extracting; `country = "unknown"` is a **default** used when the property is `undefined`.

Destructuring works directly in function parameters — a common way to accept an "options object":

```javascript
function connect({ host = "localhost", port = 5432, ssl = false } = {}) {
  return `${ssl ? "postgres+ssl" : "postgres"}://${host}:${port}`;
}

console.log(connect({ host: "db.example.com", ssl: true }));
console.log(connect());
```

The trailing `= {}` lets callers omit the argument entirely.

## Destructuring arrays

Array destructuring is positional. Skip items with empty slots and collect the rest with `...`:

```javascript
const scores = [92, 88, 75, 60];
const [first, second, ...others] = scores;
console.log(first, second, others);

const [, , third] = scores;
console.log(third);

let a = 1, b = 2;
[a, b] = [b, a];
console.log(a, b);
```

```quiz id=js2-destr-q1 type=predict skill=js2-syntax
? What does this print?
~~~
const { x = 10, y = 20, ...rest } = { x: 1, z: 3, w: 4 };
console.log(x, y, rest);
~~~
= 1 20 { z: 3, w: 4 }
> `x` exists so its default is ignored; `y` is missing so it takes 20; the remaining properties go into `rest`.
```

## Spread: copy and merge

The spread syntax `...` expands an array or object in place. It is the idiomatic way to make **shallow copies** and to merge objects — later properties win:

```javascript
const defaults = { theme: "light", fontSize: 14, autosave: true };
const userSettings = { theme: "dark" };
const settings = { ...defaults, ...userSettings };
console.log(settings);

const original = [3, 1, 2];
const sorted = [...original].sort();
console.log(original, sorted, Math.max(...original));
```

> [!WARNING] Spread copies are shallow
> `{ ...obj }` copies the top level only. Nested objects are shared between the copy and the original. Use `structuredClone(obj)` for a deep copy.

## Optional chaining and nullish coalescing

Reading deep data that may be missing used to require chains of `&&`. `?.` stops at `null` or `undefined` and returns `undefined` instead of throwing; `??` supplies a fallback **only** for `null` or `undefined`:

```javascript
const order = { customer: { name: "Grace" }, discount: 0 };

console.log(order.customer?.address?.city);
console.log(order.customer?.address?.city ?? "no city");
console.log(order.discount || 10, order.discount ?? 10);
console.log(order.notify?.());
```

`order.discount || 10` gives 10 because 0 is falsy; `??` keeps the legitimate 0. `?.()` calls a function only if it exists.

```quiz id=js2-destr-q2 type=predict skill=js2-syntax
? What does this print?
~~~
const cfg = { retries: 0, timeout: null };
console.log(cfg.retries ?? 3, cfg.timeout ?? 1000, cfg.retries || 3);
~~~
= 0 1000 3
> `??` falls back only for `null`/`undefined` (timeout), while `||` also replaces the falsy 0.
```

```quiz id=js2-destr-q3 type=truefalse skill=js2-syntax
? After `const copy = { ...original }`, changing `copy.nested.value` leaves `original.nested.value` unchanged.
= false
> Spread is a shallow copy: `copy.nested` and `original.nested` are the same object.
```

```exercise
js2-ex-config
```

> [!SUMMARY]
> - `const { a, b: renamed, c = 1, ...rest } = obj` and `const [x, , z, ...others] = arr`.
> - `{ ...a, ...b }` merges objects (later wins); `[...arr]` copies an array — both shallow.
> - `?.` reads safely through missing values; `??` falls back only for `null`/`undefined`.
