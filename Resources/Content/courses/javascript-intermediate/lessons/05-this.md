## this depends on the call

In a regular function, `this` is not fixed when the function is written: it is decided **each time the function is called**, by how it is called.

```javascript
"use strict";
const ada = {
  name: "Ada",
  hello() {
    return `Hi, I'm ${this?.name}`;
  },
};

console.log(ada.hello());

const grace = { name: "Grace", hello: ada.hello };
console.log(grace.hello());

const loose = ada.hello;
console.log(loose());
```

Called as `obj.method()`, `this` is `obj`. Called as a plain function, `this` is `undefined` (in strict mode, which modules and classes always use). The same function gives three different results.

## The lost-method bug

Passing a method as a callback detaches it from its object — a classic source of `Cannot read properties of undefined`:

```javascript
class Timer {
  constructor() {
    this.ticks = 0;
  }
  tick() {
    this.ticks++;
  }
}

const timer = new Timer();
const callbacks = [() => timer.tick(), timer.tick.bind(timer)];
callbacks.forEach(fn => fn());
console.log(timer.ticks);

try {
  [1].forEach(timer.tick);
} catch (err) {
  console.log(err.constructor.name);
}
```

Two fixes: wrap the call in an arrow function, or create a **bound** copy with `bind(obj)`, whose `this` is permanently `obj`.

## Arrow functions inherit this

Arrow functions have no `this` of their own: they use the `this` of the place where they are written. That makes them perfect for callbacks inside methods — and wrong as object methods:

```javascript
class Basket {
  constructor() {
    this.items = [];
  }
  addAll(names) {
    names.forEach(name => this.items.push(name));
    return this.items.length;
  }
}
console.log(new Basket().addAll(["tea", "cake"]));

const obj = {
  value: 42,
  arrow: () => typeof this,
  regular() { return this.value; },
};
console.log(obj.arrow(), obj.regular());
```

## call and apply

`fn.call(obj, a, b)` invokes a function with an explicit `this`; `apply` does the same with an array of arguments:

```javascript
function introduce(greeting, punctuation) {
  return `${greeting}, I'm ${this.name}${punctuation}`;
}
console.log(introduce.call({ name: "Linus" }, "Hello", "!"));
console.log(introduce.apply({ name: "Margaret" }, ["Hi", "."]));
```

```quiz id=js2-this-q1 type=predict skill=js2-this
? What does this print?
~~~
const counter = {
  count: 10,
  regular() { return this.count; },
  later() { return [1].map(() => this.count); },
};
const { regular } = counter;
console.log(counter.later(), typeof regular.call(counter), counter.regular());
~~~
= [ 10 ] number 10
> The arrow function inside `later` uses `later`'s `this` (the counter). `call(counter)` supplies `this` explicitly, and `counter.regular()` is a normal method call.
```

```quiz id=js2-this-q2 type=single skill=js2-this
? `button.addEventListener("click", this.save)` inside a class loses `this`. Which fix works?
- `addEventListener("click", this.save())`
+ `addEventListener("click", () => this.save())`
- `addEventListener("click", save)`
- `addEventListener("click", this.save.call)`
> The arrow function keeps the class's `this` and calls `save` as a method when the click happens. `this.save()` would call it immediately.
```

```quiz id=js2-this-q3 type=truefalse skill=js2-this
? Arrow functions are a good choice for object methods that read `this`.
= false
> Arrow functions take `this` from the surrounding scope, not from the object they're attached to. Use method syntax for methods.
```

```exercise
js2-ex-emitter
```

> [!SUMMARY]
> - In regular functions, `this` is set by the call: `obj.f()` → `obj`; `f()` → `undefined` (strict).
> - Detached methods lose `this`: wrap them in an arrow or `bind` them.
> - Arrow functions inherit `this` from where they're written.
> - `call`/`apply` invoke a function with an explicit `this`.
