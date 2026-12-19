---
id: js-ex-greeting
title: Greeting with defaults
kind: write
difficulty: beginner
runtime: node
lesson: js-functions
skills: js-functions
---
## Description
Write an **arrow function** `greet(name, greeting)` that returns (not prints) a string like `Good morning, Ada!`.

- `greeting` defaults to `"Hello"`.
- `name` defaults to `"friend"`.
- Surrounding spaces in `name` are removed (`"  Ada "` → `Ada`).

## Objective
Write arrow functions with default parameters and template literals.

## Starter
```javascript
const greet = () => {
  // return the greeting
};
```

## Solution
```javascript
const greet = (name = "friend", greeting = "Hello") => `${greeting}, ${name.trim()}!`;
```

## Explanation
Default parameters apply when an argument is missing (or `undefined`). A single-expression arrow function returns the template literal implicitly.

## Hints
1. Declare both parameters with defaults: `(name = "friend", greeting = "Hello")`.
2. Strings have a `trim()` method.
3. Return `` `${greeting}, ${name.trim()}!` `` — without braces, it is returned automatically.

## Tests
```test name="Custom greeting"
@@append
console.log(greet("Ada", "Good morning"));
@@expect
Good morning, Ada!
```
```test name="Defaults"
@@append
console.log(greet(), "|", greet("Linus"));
@@expect
Hello, friend! | Hello, Linus!
```
```test name="Trims spaces" hidden
@@append
console.log(greet("  Grace  ", "Hi"));
@@expect
Hi, Grace!
```

## Checks
- require `=>` Write greet as an arrow function.
