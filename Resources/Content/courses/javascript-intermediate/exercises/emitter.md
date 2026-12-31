---
id: js2-ex-emitter
title: An event emitter
kind: write
difficulty: intermediate
runtime: node
lesson: js2-this
skills: js2-this, js2-classes
---
## Description
Write a small `Emitter` class:

- `on(event, listener)` registers a listener and returns a function that removes it;
- `once(event, listener)` registers a listener that runs only for the next emit;
- `emit(event, ...args)` calls that event's listeners **in registration order**, passing the arguments, with `this` set to the emitter (for regular functions), and returns how many listeners ran.

## Objective
Manage listeners and control what `this` is inside callbacks.

## Starter
```javascript
class Emitter {
  on(event, listener) {}

  once(event, listener) {}

  emit(event, ...args) {
    return 0;
  }
}
```

## Solution
```javascript
class Emitter {
  #listeners = new Map();

  on(event, listener) {
    if (!this.#listeners.has(event)) this.#listeners.set(event, []);
    this.#listeners.get(event).push(listener);
    return () => {
      const list = this.#listeners.get(event) ?? [];
      const index = list.indexOf(listener);
      if (index !== -1) list.splice(index, 1);
    };
  }

  once(event, listener) {
    const off = this.on(event, function (...args) {
      off();
      return listener.apply(this, args);
    });
    return off;
  }

  emit(event, ...args) {
    const list = [...(this.#listeners.get(event) ?? [])];
    for (const listener of list) listener.apply(this, args);
    return list.length;
  }
}
```

## Explanation
The returned closure remembers which listener to remove, so callers never need a handle or an id. `emit` iterates over a copy, so a `once` listener removing itself doesn't disturb the loop. `listener.apply(this, args)` sets `this` to the emitter — inside `once`, the wrapper is a regular `function` on purpose, so it receives that `this` and forwards it.

## Hints
1. Keep a `Map` from event name to an array of listeners.
2. `on` returns `() => { ... splice ... }`; `once` wraps the listener in a function that first calls that remover.
3. In `emit`, loop over a copy of the array and call `listener.apply(this, args)`.

## Tests
```test name="on, once, off"
@@append
const e = new Emitter();
const log = [];
const off = e.on("msg", text => log.push("a:" + text));
e.once("msg", text => log.push("once:" + text));
console.log(e.emit("msg", "hi"), e.emit("msg", "again"));
off();
console.log(e.emit("msg", "silent"), log.join(" "));
@@expect
2 1
0 a:hi once:hi a:again
```
```test name="this and arguments"
@@append
const e = new Emitter();
let seen;
e.on("sum", function (a, b, c) { seen = [this === e, a + b + c]; });
console.log(e.emit("sum", 1, 2, 3), seen, e.emit("nothing"));
@@expect
1 [ true, 6 ] 0
```
```test name="Order and independence" hidden
@@append
const e = new Emitter();
const order = [];
e.on("x", () => order.push(1));
const off2 = e.on("x", () => order.push(2));
e.on("x", () => order.push(3));
e.on("y", () => order.push("y"));
off2();
off2();
e.emit("x");
console.log(order.join(","));
@@expect
1,3
```
