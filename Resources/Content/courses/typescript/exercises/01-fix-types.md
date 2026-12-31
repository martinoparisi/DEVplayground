---
id: ts-ex-fix-types
title: Fix the type errors
kind: fix
difficulty: beginner
runtime: typescript
lesson: ts-types
skills: ts-basics
---
## Description
This program doesn't type-check. Run it to see the errors, then fix the **types and calls** so it compiles and prints:

```text
Total: 36.40
Items: 3
```

Keep the annotations — fix the code so it agrees with them, don't remove them or use `any`.

## Objective
Read type errors and fix the code they point to.

## Starter
```typescript
function total(prices: number[]): number {
  return prices.reduce((sum, p) => sum + p, 0);
}

function describe(count: number): string {
  return "Items: " + count;
}

const prices: number[] = [12.5, "8.90", 15];
const sum: string = total(prices);
console.log(`Total: ${sum.toFixed(2)}`);
console.log(describe(prices.length.toString()));
```

## Solution
```typescript
function total(prices: number[]): number {
  return prices.reduce((sum, p) => sum + p, 0);
}

function describe(count: number): string {
  return "Items: " + count;
}

const prices: number[] = [12.5, 8.9, 15];
const sum: number = total(prices);
console.log(`Total: ${sum.toFixed(2)}`);
console.log(describe(prices.length));
```

## Explanation
Three mismatches: a string inside a `number[]`, a `number` result stored in a `string` variable, and a string passed where `describe` expects a number. Each error message names the expected and actual types.

## Hints
1. Read the first error: which value is not a number in the array?
2. `total` returns `number` — what should the type of `sum` be?
3. `describe` wants a number; pass `prices.length` directly.

## Tests
```test name="Compiles and prints totals"
Total: 36.40
Items: 3
```

## Checks
- forbid `\bany\b` Don't silence the checker with any.
