---
id: js-ex-fix-equality
title: Fix the loose comparison
kind: fix
difficulty: beginner
runtime: node
lesson: js-values
skills: js-basics
---
## Description
`isAnswer(value)` should return `true` only for the **number** `42` — not for the string `"42"`, not for `"042"` and not for `[42]`. It currently uses loose equality and accepts all of them. Fix it.

## Objective
Use strict equality to avoid type coercion bugs.

## Starter
```javascript
function isAnswer(value) {
  return value == 42;
}
```

## Solution
```javascript
function isAnswer(value) {
  return value === 42;
}
```

## Explanation
`==` converts both sides to a common type: `"42"`, `"042"` and `[42]` all become the number 42. `===` requires the same type, so only the number passes.

## Hints
1. Try `console.log("42" == 42, [42] == 42)` in the Run panel.
2. Which operator compares without converting types?
3. Replace `==` with `===`.

## Tests
```test name="Number 42"
@@append
console.log(isAnswer(42));
@@expect
true
```
```test name="Look-alikes are rejected"
@@append
console.log(isAnswer("42"), isAnswer("042"), isAnswer([42]), isAnswer(41));
@@expect
false false false false
```
