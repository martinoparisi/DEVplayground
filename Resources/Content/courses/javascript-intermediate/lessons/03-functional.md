## Functions that take and return functions

A **higher-order function** receives a function, returns one, or both. You already use them: `map`, `filter` and `reduce` take a callback.

```javascript
const orders = [
  { id: 1, total: 40, paid: true },
  { id: 2, total: 15, paid: false },
  { id: 3, total: 60, paid: true },
];

const paidTotal = orders
  .filter(o => o.paid)
  .map(o => o.total)
  .reduce((sum, t) => sum + t, 0);
console.log(paidTotal);
```

`reduce` folds an array into a single value: the callback receives the **accumulator** and the current item and returns the new accumulator. Always pass the initial value (`0` here) — without it, an empty array throws.

```javascript
const words = ["apple", "avocado", "banana", "blueberry", "cherry"];
const byLetter = words.reduce((acc, w) => {
  (acc[w[0]] ??= []).push(w);
  return acc;
}, {});
console.log(byLetter);
```

## Composing functions

Small single-purpose functions can be chained into a pipeline. A `pipe` helper takes functions and returns a new function that applies them left to right:

```javascript
const pipe = (...fns) => input => fns.reduce((value, fn) => fn(value), input);

const trim = s => s.trim();
const lower = s => s.toLowerCase();
const slug = s => s.replace(/[^a-z0-9]+/g, "-");

const toSlug = pipe(trim, lower, slug);
console.log(toSlug("  Hello World, JS!  "));
```

## Functions that remember: memoization

A closure can keep a private cache. A **memoized** function returns the stored result when called again with the same argument:

```javascript
function memoize(fn) {
  const cache = new Map();
  return arg => {
    if (!cache.has(arg)) cache.set(arg, fn(arg));
    return cache.get(arg);
  };
}

let computations = 0;
const square = memoize(n => { computations++; return n * n; });
console.log(square(9), square(9), square(4), computations);
```

Memoize only **pure** functions: same input, same output, no side effects.

```quiz id=js2-fn-q1 type=predict skill=js2-functional
? What does this print?
~~~
const compose = (f, g) => x => f(g(x));
const inc = x => x + 1;
const double = x => x * 2;
console.log(compose(inc, double)(5), compose(double, inc)(5));
~~~
= 11 12
> `compose(f, g)` applies `g` first: inc(double(5)) is 11, double(inc(5)) is 12.
```

## Immutable updates

Mutating shared data causes bugs that are hard to trace (and breaks UI libraries like React that compare references). Build new values instead:

```javascript
const cart = { items: [{ id: 1, qty: 1 }], coupon: null };

const added = { ...cart, items: [...cart.items, { id: 2, qty: 3 }] };
const updated = { ...added, items: added.items.map(i => i.id === 1 ? { ...i, qty: i.qty + 1 } : i) };
const removed = { ...updated, items: updated.items.filter(i => i.id !== 2) };

console.log(JSON.stringify(cart.items), JSON.stringify(updated.items), JSON.stringify(removed.items));

const sorted = [3, 1, 2].toSorted();
console.log(sorted, Object.isFrozen(Object.freeze({ a: 1 })));
```

`toSorted`, `toReversed` and `with(index, value)` are non-mutating versions of `sort`, `reverse` and index assignment.

```quiz id=js2-fn-q2 type=single skill=js2-functional
? Which call does **not** change the original array `a`?
- `a.sort()`
- `a.push(4)`
+ `a.toSorted()`
- `a.reverse()`
> `sort`, `push` and `reverse` mutate in place; `toSorted` returns a new sorted array.
```

```quiz id=js2-fn-q3 type=truefalse skill=js2-functional
? `[].reduce((a, b) => a + b)` returns 0.
= false
> Without an initial value, reducing an empty array throws a TypeError. Pass the initial value: `reduce(fn, 0)`.
```

```exercise
js2-ex-pipe
```

> [!SUMMARY]
> - `map` transforms, `filter` selects, `reduce` folds — always give `reduce` an initial value.
> - `pipe(...fns)` composes small functions into one.
> - Closures can hold a private cache: memoize pure functions.
> - Update data immutably with spread, `map`, `filter`, `toSorted`.
