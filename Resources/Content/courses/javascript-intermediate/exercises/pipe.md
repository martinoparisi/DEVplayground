---
id: js2-ex-pipe
title: pipe, memoize and immutable updates
kind: write
difficulty: intermediate
runtime: node
lesson: js2-functional
skills: js2-functional
---
## Description
Write three small utilities:

- `pipe(...fns)` returns a function that passes its argument through `fns` from left to right (`pipe()` returns the argument unchanged);
- `memoize(fn)` returns a version of a one-argument function that computes each result only once;
- `setQuantity(cart, id, qty)` returns a **new** cart where the item with that `id` has the new `qty`; with `qty` 0 the item is removed. The original cart and its items must not change.

## Objective
Build higher-order functions and update data immutably.

## Checks
- forbid `\.splice\(|\.push\(` Don't mutate the cart: build new arrays instead.

## Starter
```javascript
function pipe(...fns) {
  return x => x;
}

function memoize(fn) {
  return fn;
}

function setQuantity(cart, id, qty) {
  const item = cart.items.find(i => i.id === id);
  item.qty = qty;
  return cart;
}
```

## Solution
```javascript
function pipe(...fns) {
  return input => fns.reduce((value, fn) => fn(value), input);
}

function memoize(fn) {
  const cache = new Map();
  return arg => {
    if (!cache.has(arg)) cache.set(arg, fn(arg));
    return cache.get(arg);
  };
}

function setQuantity(cart, id, qty) {
  const items = qty === 0
    ? cart.items.filter(item => item.id !== id)
    : cart.items.map(item => (item.id === id ? { ...item, qty } : item));
  return { ...cart, items };
}
```

## Explanation
`reduce` threads the value through each function in turn, and with no functions it simply returns the initial value. The cache lives in the closure created by `memoize`, private to each memoized function. `map` and `filter` always produce new arrays, and `{ ...item, qty }` copies the changed item, so the caller's cart is untouched.

## Hints
1. `pipe`: `input => fns.reduce((value, fn) => fn(value), input)`.
2. `memoize`: keep a `Map` in the closure; check `cache.has(arg)` before calling `fn`.
3. `setQuantity`: `filter` to remove, `map` with `{ ...item, qty }` to change, then `{ ...cart, items }`.

## Tests
```test name="pipe"
@@append
const wordCount = pipe(s => s.trim(), s => s.split(/\s+/), words => words.length);
console.log(wordCount("  to be or not  "), pipe()(7), pipe(x => x * 2, x => x + 1)(5));
@@expect
4 7 11
```
```test name="memoize"
@@append
let calls = 0;
const slowSquare = memoize(n => { calls++; return n * n; });
console.log(slowSquare(12), slowSquare(12), slowSquare(3), calls);
@@expect
144 144 9 2
```
```test name="Immutable cart"
@@append
const cart = { owner: "Ada", items: [{ id: 1, qty: 1 }, { id: 2, qty: 4 }] };
const more = setQuantity(cart, 1, 3);
const fewer = setQuantity(more, 2, 0);
console.log(JSON.stringify(cart.items), JSON.stringify(more.items), JSON.stringify(fewer.items), fewer.owner, more.items[1] === cart.items[1]);
@@expect
[{"id":1,"qty":1},{"id":2,"qty":4}] [{"id":1,"qty":3},{"id":2,"qty":4}] [{"id":1,"qty":3}] Ada true
```
