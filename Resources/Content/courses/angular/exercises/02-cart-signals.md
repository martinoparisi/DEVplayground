---
id: ng-ex-cart-signals
title: A cart store with signals
kind: write
difficulty: intermediate
runtime: typescript
lesson: ng-signals
skills: ng-signals
---
## Description
Complete `CartStore` in `main.ts` using the signal API from `signals.ts` (identical to Angular's):

- `items`: a signal holding `CartItem[]`;
- `count`: a computed total quantity; `total`: a computed sum of `price * quantity` rounded to 2 decimals;
- `add(item)`: adds the item, or increases the quantity if the same `sku` is already there;
- `remove(sku)`: removes the line.

Never mutate the array inside the signal — always set a new one.

## Objective
Model state with signals and derived values with computed.

## Starter
```typescript file=main.ts
import { computed, signal } from "./signals.ts";

type CartItem = { sku: string; price: number; quantity: number };

class CartStore {
  items = signal<CartItem[]>([]);
  count = computed(() => 0);
  total = computed(() => 0);

  add(item: CartItem) {
    this.items().push(item);
  }

  remove(sku: string) {}
}
```
```typescript file=signals.ts
// A stand-in for @angular/core signals with the same API.
type Reader = { markDirty(): void };
let active: Reader | null = null;

export type Signal<T> = (() => T) & { set(value: T): void; update(fn: (value: T) => T): void };

export function signal<T>(initial: T): Signal<T> {
  let value = initial;
  const readers = new Set<Reader>();
  const read = (() => { if (active) readers.add(active); return value; }) as Signal<T>;
  read.set = (next: T) => { if (!Object.is(next, value)) { value = next; [...readers].forEach(r => r.markDirty()); } };
  read.update = (fn: (value: T) => T) => read.set(fn(value));
  return read;
}

export function computed<T>(fn: () => T): () => T {
  let cached!: T;
  let dirty = true;
  const readers = new Set<Reader>();
  const self: Reader = { markDirty() { if (!dirty) { dirty = true; [...readers].forEach(r => r.markDirty()); } } };
  return () => {
    if (active) readers.add(active);
    if (dirty) { const previous = active; active = self; cached = fn(); active = previous; dirty = false; }
    return cached;
  };
}
```

## Solution
```typescript file=main.ts
import { computed, signal } from "./signals.ts";

type CartItem = { sku: string; price: number; quantity: number };

class CartStore {
  items = signal<CartItem[]>([]);
  count = computed(() => this.items().reduce((sum, i) => sum + i.quantity, 0));
  total = computed(() => Math.round(this.items().reduce((sum, i) => sum + i.price * i.quantity, 0) * 100) / 100);

  add(item: CartItem) {
    this.items.update(list =>
      list.some(i => i.sku === item.sku)
        ? list.map(i => (i.sku === item.sku ? { ...i, quantity: i.quantity + item.quantity } : i))
        : [...list, item]);
  }

  remove(sku: string) {
    this.items.update(list => list.filter(i => i.sku !== sku));
  }
}
```
```typescript file=signals.ts
// A stand-in for @angular/core signals with the same API.
type Reader = { markDirty(): void };
let active: Reader | null = null;

export type Signal<T> = (() => T) & { set(value: T): void; update(fn: (value: T) => T): void };

export function signal<T>(initial: T): Signal<T> {
  let value = initial;
  const readers = new Set<Reader>();
  const read = (() => { if (active) readers.add(active); return value; }) as Signal<T>;
  read.set = (next: T) => { if (!Object.is(next, value)) { value = next; [...readers].forEach(r => r.markDirty()); } };
  read.update = (fn: (value: T) => T) => read.set(fn(value));
  return read;
}

export function computed<T>(fn: () => T): () => T {
  let cached!: T;
  let dirty = true;
  const readers = new Set<Reader>();
  const self: Reader = { markDirty() { if (!dirty) { dirty = true; [...readers].forEach(r => r.markDirty()); } } };
  return () => {
    if (active) readers.add(active);
    if (dirty) { const previous = active; active = self; cached = fn(); active = previous; dirty = false; }
    return cached;
  };
}
```

## Explanation
`update` receives the current array and returns a new one, so the signal notices the change (a pushed array would be the same object and nothing would update). The computed values recalculate only when `items` changes.

## Hints
1. `count = computed(() => this.items().reduce(...))`.
2. In `add`, use `this.items.update(list => ...)` with `map` for existing SKUs and spread for new ones.
3. `remove` filters the SKU out with `update` too.

## Tests
```test name="Add, merge and remove"
@@append
const cart = new CartStore();
cart.add({ sku: "mug", price: 8.5, quantity: 1 });
cart.add({ sku: "pen", price: 1.2, quantity: 3 });
cart.add({ sku: "mug", price: 8.5, quantity: 2 });
console.log(cart.items().length, cart.count(), cart.total());
cart.remove("pen");
console.log(cart.items().length, cart.count(), cart.total());
@@expect
2 6 29.1
1 3 25.5
```
```test name="State is replaced, not mutated" hidden
@@append
const cart = new CartStore();
const before = cart.items();
cart.add({ sku: "a", price: 1, quantity: 1 });
console.log(before.length, cart.items().length, before === cart.items());
@@expect
0 1 false
```
