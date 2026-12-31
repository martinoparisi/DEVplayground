---
id: js-ex-hello
title: First lines of JavaScript
kind: write
difficulty: beginner
runtime: node
lesson: js-intro
skills: js-basics
---
## Description
Print exactly:

```text
Hello, JavaScript!
3 + 4 = 7
```

The second line must be **computed**: print the text `3 + 4 =` followed by the result of the expression `3 + 4`.

## Objective
Use `console.log` with strings and expressions.

## Starter
```javascript
// Two console.log calls.
```

## Solution
```javascript
console.log("Hello, JavaScript!");
console.log("3 + 4 =", 3 + 4);
```

## Explanation
`console.log` separates its arguments with a space, so the text and the computed number appear as `3 + 4 = 7`.

## Hints
1. Each `console.log(...)` prints one line.
2. Pass two arguments to the second call: a string and an expression.
3. `console.log("3 + 4 =", 3 + 4);`

## Tests
```test name="Output"
Hello, JavaScript!
3 + 4 = 7
```

## Checks
- require `3\s*\+\s*4\s*\)` Compute 3 + 4 in code rather than typing 7.
