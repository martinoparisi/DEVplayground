## Function declarations

```javascript
function greet(name) {
  return `Hello, ${name}!`;
}

console.log(greet("Ada"));
console.log(greet());
```

Calling a function with fewer arguments than parameters is allowed: missing ones are `undefined`, so the second call prints `Hello, undefined!`. **Default parameters** fix that:

```javascript
function greet(name = "stranger") {
  return `Hello, ${name}!`;
}
console.log(greet(), greet("Grace"));
```

## Arrow functions

Arrow functions are a compact syntax, ideal for short functions passed to other functions:

```javascript
const square = (n) => n * n;
const add = (a, b) => a + b;
const describe = (user) => {
  const status = user.active ? "active" : "inactive";
  return `${user.name} (${status})`;
};

console.log(square(7), add(2, 3), describe({ name: "Linus", active: true }));
```

With a single expression after `=>`, its value is returned implicitly. With braces you need an explicit `return`.

> [!MISTAKE] Braces swallow the return value
> `const square = n => { n * n };` returns `undefined`: the braces make it a block, and the block has no `return`. Write `n => n * n` or `n => { return n * n; }`.

```quiz id=js-fn-q1 type=predict skill=js-functions
? What does this print?
~~~
const a = x => x + 1;
const b = x => { x + 1 };
console.log(a(1), b(1));
~~~
= 2 undefined
> `b`'s body is a block without `return`, so it returns `undefined`.
```

## Functions are values

Functions can be stored in variables, passed as arguments and returned from other functions. A function that receives or returns a function is called a **higher-order function**:

```javascript
function applyTwice(fn, value) {
  return fn(fn(value));
}

console.log(applyTwice((x) => x * 3, 2));
console.log(applyTwice((s) => s + "!", "hey"));

const operations = { add: (a, b) => a + b, mul: (a, b) => a * b };
console.log(operations.mul(6, 7));
```

This is the foundation of array methods (`map`, `filter`), event handlers and callbacks.

## Rest parameters

`...args` collects any number of arguments into an array:

```javascript
function sum(...numbers) {
  let total = 0;
  for (const n of numbers) total += n;
  return total;
}
console.log(sum(), sum(1, 2), sum(1, 2, 3, 4));
```

```quiz id=js-fn-q2 type=single skill=js-functions
? What does `greet()` return for `function greet(name) { return "Hi " + name; }`?
- An error
+ `"Hi undefined"`
- `"Hi "`
- `"Hi null"`
> Missing arguments are `undefined`, and string concatenation turns it into the text "undefined".
```

```quiz id=js-fn-q3 type=predict skill=js-functions
? What does this print?
~~~
const compose = (f, g) => x => f(g(x));
const inc = n => n + 1;
const dbl = n => n * 2;
console.log(compose(inc, dbl)(5), compose(dbl, inc)(5));
~~~
= 11 12
> `compose(f, g)(x)` applies `g` first: inc(dbl(5)) = 11 and dbl(inc(5)) = 12.
```

```exercise
js-ex-greeting
```

> [!SUMMARY]
> - Declare with `function name(params) { ... }` or `const name = (params) => expr`.
> - Missing arguments are `undefined`; use default parameters.
> - Arrow functions with braces need an explicit `return`.
> - Functions are values: pass them, return them, store them.
