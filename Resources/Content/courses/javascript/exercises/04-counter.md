---
id: js-ex-counter
title: A counter with private state
kind: write
difficulty: intermediate
runtime: node
lesson: js-scope
skills: js-scope, js-functions
---
## Description
Write `createCounter(start = 0)` returning an object with three methods:

- `increment()` adds 1 and returns the new value,
- `decrement()` subtracts 1 and returns the new value,
- `reset()` goes back to `start` and returns it.

The current value must **not** be stored as a property of the returned object — keep it in a closure.

## Objective
Use a closure to hold private state.

## Starter
```javascript
function createCounter(start = 0) {
  // keep the value in a variable here, return an object with three methods
}
```

## Solution
```javascript
function createCounter(start = 0) {
  let value = start;
  return {
    increment: () => ++value,
    decrement: () => --value,
    reset: () => (value = start),
  };
}
```

## Explanation
`value` lives in the scope of each `createCounter` call. The three arrow functions close over it, so they share it while code outside cannot reach it.

## Hints
1. Declare `let value = start;` inside `createCounter`.
2. Return an object literal whose properties are functions that change `value`.
3. `++value` increments and evaluates to the new value.

## Tests
```test name="Counting"
@@append
const c = createCounter();
c.increment(); c.increment();
console.log(c.increment(), c.decrement());
@@expect
3 2
```
```test name="Start and reset"
@@append
const c = createCounter(10);
c.decrement();
console.log(c.reset(), c.increment());
@@expect
10 11
```
```test name="Independent and private"
@@append
const a = createCounter(), b = createCounter();
a.increment(); a.increment();
console.log(b.increment(), Object.values(a).every(v => typeof v === "function"));
@@expect
1 true
```
