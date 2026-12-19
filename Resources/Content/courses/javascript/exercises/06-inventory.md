---
id: js-ex-inventory
title: Inventory class
kind: write
difficulty: intermediate
runtime: node
lesson: js-objects
skills: js-objects
---
## Description
Write a class `Inventory`:

- `add(name, qty)` adds stock (creating the item if needed) and returns the inventory so calls can be chained. Throw an `Error` if `qty` is not a positive integer.
- `remove(name, qty)` removes stock; throw an `Error` with message `not enough <name>` if there isn't enough.
- `count(name)` returns the quantity (0 for unknown items).
- `toJSON()` returns a plain object `{ name: qty, ... }` with items sorted by name, omitting items at 0.

## Objective
Model state and rules with a class.

## Starter
```javascript
class Inventory {
}
```

## Solution
```javascript
class Inventory {
  #items = {};

  add(name, qty) {
    if (!Number.isInteger(qty) || qty <= 0) throw new Error("qty must be a positive integer");
    this.#items[name] = (this.#items[name] ?? 0) + qty;
    return this;
  }

  remove(name, qty) {
    if (this.count(name) < qty) throw new Error(`not enough ${name}`);
    this.#items[name] -= qty;
    return this;
  }

  count(name) {
    return this.#items[name] ?? 0;
  }

  toJSON() {
    const result = {};
    for (const name of Object.keys(this.#items).sort()) {
      if (this.#items[name] > 0) result[name] = this.#items[name];
    }
    return result;
  }
}
```

## Explanation
A private `#items` object maps names to quantities. `?? 0` treats unknown items as zero. `JSON.stringify` automatically calls a `toJSON()` method, so the tests can print the inventory directly.

## Hints
1. Store quantities in an object field, e.g. `#items = {}`.
2. Use `(this.#items[name] ?? 0) + qty` when adding; return `this` to allow chaining.
3. `Number.isInteger(qty) && qty > 0` validates; `Object.keys(...).sort()` orders names.

## Tests
```test name="Add and count"
@@append
const inv = new Inventory().add("pen", 5).add("ink", 2).add("pen", 1);
console.log(inv.count("pen"), inv.count("ink"), inv.count("paper"));
@@expect
6 2 0
```
```test name="Remove and JSON"
@@append
const inv = new Inventory().add("zip", 1).add("box", 3);
inv.remove("zip", 1);
console.log(JSON.stringify(inv));
@@expect
{"box":3}
```
```test name="Errors"
@@append
const inv = new Inventory().add("cup", 1);
for (const action of [() => inv.remove("cup", 2), () => inv.add("cup", 0), () => inv.add("cup", 1.5)]) {
  try { action(); console.log("ok"); } catch (e) { console.log("error:", e.message.startsWith("not enough") ? e.message : "invalid"); }
}
@@expect
error: not enough cup
error: invalid
error: invalid
```
