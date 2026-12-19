---
id: ts-ex-shapes
title: Area of shapes
kind: write
difficulty: intermediate
runtime: typescript
lesson: ts-unions
skills: ts-unions, ts-objects
---
## Description
Define a **discriminated union** `Shape` with three members:

- `{ kind: "circle"; radius: number }`
- `{ kind: "rect"; width: number; height: number }`
- `{ kind: "triangle"; base: number; height: number }`

and a function `area(shape: Shape): number` that handles every kind with a `switch` on `kind`, including a `never` exhaustiveness check in `default`.

## Objective
Model alternatives with a discriminated union and narrow on it.

## Starter
```typescript
// type Shape = ...

function area(shape: any): number {
  return 0;
}
```

## Solution
```typescript
type Shape =
  | { kind: "circle"; radius: number }
  | { kind: "rect"; width: number; height: number }
  | { kind: "triangle"; base: number; height: number };

function area(shape: Shape): number {
  switch (shape.kind) {
    case "circle":
      return Math.PI * shape.radius ** 2;
    case "rect":
      return shape.width * shape.height;
    case "triangle":
      return (shape.base * shape.height) / 2;
    default: {
      const unreachable: never = shape;
      return unreachable;
    }
  }
}
```

## Explanation
Each union member carries a literal `kind`. Inside each `case`, TypeScript narrows `shape` to that member, so accessing `radius` or `base` is safe. The `never` assignment fails to compile if a new kind is added and not handled.

## Hints
1. Write the union with `|` between three object types, each with its own `kind` literal.
2. `switch (shape.kind)` and return the formula in each `case`.
3. In `default`, `const unreachable: never = shape; return unreachable;`.

## Tests
```test name="Rectangle and triangle"
@@append
console.log(area({ kind: "rect", width: 3, height: 4 }), area({ kind: "triangle", base: 6, height: 5 }));
@@expect
12 15
```
```test name="Circle"
@@append
console.log(area({ kind: "circle", radius: 2 }).toFixed(3));
@@expect
12.566
```

## Checks
- require `type\s+Shape` Declare the Shape union type.
- require `never` Add an exhaustiveness check with never.
- forbid `\bany\b` Type the parameter as Shape, not any.
