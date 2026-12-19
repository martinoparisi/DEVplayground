## Block scope

Variables declared with `let` and `const` exist only inside the block `{ }` where they are declared:

```javascript
const message = "outer";
if (true) {
  const message = "inner";
  const onlyHere = 1;
  console.log(message);
}
console.log(message);
console.log(typeof onlyHere);
```

The inner `message` **shadows** the outer one inside the block; outside, the outer one is visible again. `onlyHere` does not exist outside its block, so `typeof` reports `undefined`.

## Functions see outward, not inward

A function can read variables from the scopes that surround it. Code outside cannot see variables declared inside the function:

```javascript
const taxRate = 0.22;

function gross(net) {
  const total = net * (1 + taxRate);
  return Math.round(total * 100) / 100;
}

console.log(gross(100));
console.log(typeof total);
```

## Closures

Here is the key idea: a function keeps access to the variables of the scope where it was **created**, even after that scope has finished running. The function plus those remembered variables is a **closure**.

```javascript
function makeCounter() {
  let count = 0;
  return () => {
    count += 1;
    return count;
  };
}

const counterA = makeCounter();
const counterB = makeCounter();
console.log(counterA(), counterA(), counterA());
console.log(counterB());
```

Each call to `makeCounter` creates a fresh `count`. The returned arrow function closes over *that* `count`. `counterA` and `counterB` have independent counts, and no outside code can modify them directly — closures give you **private state**.

```quiz id=js-scope-q1 type=predict skill=js-scope
? What does this print?
~~~
function multiplier(factor) {
  return n => n * factor;
}
const triple = multiplier(3);
const half = multiplier(0.5);
console.log(triple(10), half(10), triple(half(4)));
~~~
= 30 5 6
> Each returned function remembers its own `factor`. half(4) = 2, triple(2) = 6.
```

## A classic pitfall: var in loops

With `var`, all iterations share one variable; with `let`, each iteration gets its own. Closures created in the loop reveal the difference:

```javascript
const withVar = [];
for (var i = 0; i < 3; i++) withVar.push(() => i);
const withLet = [];
for (let j = 0; j < 3; j++) withLet.push(() => j);
console.log(withVar.map((f) => f()), withLet.map((f) => f()));
```

`var` prints `[3, 3, 3]` because all three closures see the same `i`, which ended at 3. `let` prints `[0, 1, 2]`. Another reason never to use `var`.

```quiz id=js-scope-q2 type=single skill=js-scope
? Why can't code outside `makeCounter` set `count` to 100?
- `count` is a constant
+ `count` lives in `makeCounter`'s scope; only the closure can reach it
- JavaScript forbids changing numbers
> The variable is not in any scope visible from outside; the closure is the only way in.
```

```quiz id=js-scope-q3 type=truefalse skill=js-scope
? Two counters created by separate calls to `makeCounter()` share the same `count`.
= false
> Each call creates a new scope with its own `count`.
```

```exercise
js-ex-counter
```

> [!SUMMARY]
> - `let`/`const` are block-scoped; inner declarations can shadow outer ones.
> - Functions can read outer variables, not the other way around.
> - A closure is a function plus the variables it captured when created — useful for private state.
> - Prefer `let` in loops; `var` shares one variable across iterations.
