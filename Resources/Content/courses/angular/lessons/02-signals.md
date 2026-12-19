## Reactive state with signals

A **signal** is a value that notifies whoever reads it when it changes. Angular uses signals to know exactly which parts of a template must update — no diffing of the whole component.

```ts norun
import { signal, computed, effect } from "@angular/core";

const quantity = signal(1);                         // writable
const unitPrice = signal(8.5);
const total = computed(() => quantity() * unitPrice());   // derived, read-only, cached

effect(() => console.log(`Total is now ${total()}`)); // re-runs when total changes

quantity.set(3);
quantity.update(q => q + 1);
```

- Read a signal by **calling** it: `quantity()`.
- Write with `set(value)` or `update(fn)`.
- `computed` re-evaluates lazily only when a dependency changed; `effect` runs side effects (logging, saving to storage).

## How it works inside

The idea is small enough to implement yourself. When a `computed` (or effect) runs, it records every signal it reads; when one of those signals changes, it is marked stale. This runnable version follows the same API:

```typescript
type Reader = { markDirty(): void };
let active: Reader | null = null;

function signal<T>(initial: T) {
  let value = initial;
  const readers = new Set<Reader>();
  const read = () => { if (active) readers.add(active); return value; };
  read.set = (next: T) => { if (next !== value) { value = next; [...readers].forEach(r => r.markDirty()); } };
  read.update = (fn: (v: T) => T) => read.set(fn(value));
  return read;
}

function computed<T>(fn: () => T) {
  let cached: T, dirty = true;
  const readers = new Set<Reader>();
  const self: Reader = { markDirty() { if (!dirty) { dirty = true; [...readers].forEach(r => r.markDirty()); } } };
  return () => {
    if (active) readers.add(active);
    if (dirty) { const previous = active; active = self; cached = fn(); active = previous; dirty = false; }
    return cached;
  };
}

const quantity = signal(1);
const price = signal(8.5);
let evaluations = 0;
const total = computed(() => { evaluations++; return quantity() * price(); });

console.log(total(), total(), "evaluations:", evaluations);   // cached: evaluated once
quantity.set(3);
console.log(total(), "evaluations:", evaluations);
quantity.set(3);                                                 // same value: nothing changes
console.log(total(), "evaluations:", evaluations);
```

Angular's real implementation adds effects scheduling, equality functions and integration with change detection — but the dependency tracking is exactly this.

## Signals in components

Component state becomes signals, derived values become `computed`, and the template reads them by calling them: `{{ total() }}`. Inputs are signals too (`input()`), so derived values update automatically when the parent passes new data.

```quiz id=ng-sig-q1 type=predict skill=ng-signals lang=typescript
? What does this print? (Use the same tiny signal implementation idea: a counter of evaluations.)
~~~
let runs = 0;
let value = 2;
let cache: number | null = null;
const double = () => { if (cache === null) { runs++; cache = value * 2; } return cache; };
double(); double();
value = 5; cache = null;
console.log(double(), runs);
~~~
= 10 2
> The derived value is cached until its input changes and the cache is invalidated — the same idea as computed().
```

```quiz id=ng-sig-q2 type=multiple skill=ng-signals
? Which statements about Angular signals are true?
+ You read a signal by calling it, e.g. `count()`
+ `computed` values are read-only
- `effect` is the right place to derive values shown in the template
+ `update(fn)` sets a new value computed from the current one
> Derived values belong in computed; effects are for side effects.
```

```exercise
ng-ex-cart-signals
```

> [!SUMMARY]
> - `signal` holds state (`()` to read, `set`/`update` to write).
> - `computed` derives cached, read-only values; `effect` performs side effects.
> - Dependency tracking records which signals each computation reads.
