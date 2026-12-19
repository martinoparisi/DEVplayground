## Union and literal types

A **union** `A | B` means "either A or B". **Literal types** restrict a value to specific constants:

```typescript
type Status = "pending" | "shipped" | "delivered";

function badge(status: Status): string {
  return status === "delivered" ? "✓ " + status : status;
}

console.log(badge("shipped"), badge("delivered"));
```

`badge("sent")` would not compile: `"sent"` is not one of the allowed values. This replaces whole categories of string typos.

## Narrowing

With a union you can only use what all members share. Checks inside `if`/`switch` **narrow** the type in that branch:

```typescript
function formatId(id: number | string): string {
  if (typeof id === "number") {
    return id.toFixed(0).padStart(6, "0");   // id: number here
  }
  return id.toUpperCase();                   // id: string here
}

console.log(formatId(42), formatId("ab12"));
```

Other narrowing tools: `Array.isArray(x)`, `x instanceof Date`, `"prop" in x`, truthiness checks and comparisons with literals.

## Discriminated unions

Give each member of a union a common literal property — the **discriminant** — and `switch` on it:

```typescript
type Shape =
  | { kind: "circle"; radius: number }
  | { kind: "rect"; width: number; height: number }
  | { kind: "square"; side: number };

function area(shape: Shape): number {
  switch (shape.kind) {
    case "circle":
      return Math.PI * shape.radius ** 2;
    case "rect":
      return shape.width * shape.height;
    case "square":
      return shape.side ** 2;
  }
}

const shapes: Shape[] = [{ kind: "circle", radius: 1 }, { kind: "rect", width: 2, height: 3 }, { kind: "square", side: 4 }];
console.log(shapes.map((s) => area(s).toFixed(2)).join(", "));
```

Inside `case "circle"`, TypeScript knows `shape` has `radius`. This pattern models API responses, events and state machines precisely.

## Exhaustiveness with never

`never` is the type with no values. Assigning to it in a `default` branch makes TypeScript complain when a new union member is not handled:

```typescript
type Light = "red" | "yellow" | "green";

function next(light: Light): Light {
  switch (light) {
    case "red": return "green";
    case "green": return "yellow";
    case "yellow": return "red";
    default: {
      const unreachable: never = light;
      return unreachable;
    }
  }
}

console.log(next("red"), next("green"));
```

Add `"blinking"` to `Light` and the checker immediately points at the `default` branch.

```quiz id=ts-union-q1 type=single skill=ts-unions
? Inside `if (typeof v === "string") { ... }` where `v: string | number`, what is `v`'s type?
+ `string`
- `string | number`
- `unknown`
> The typeof check narrows the union in that branch.
```

```quiz id=ts-union-q2 type=single skill=ts-unions
? What is the main benefit of a discriminant property like `kind`?
+ `switch (x.kind)` narrows each branch to the right member automatically
- It makes objects smaller
- It is required for interfaces
> Each case knows exactly which properties exist.
```

```quiz id=ts-union-q3 type=truefalse skill=ts-unions
? Assigning a value to a variable of type `never` compiles only if all cases were handled before.
= true
> If any union member remains, the value isn't `never` and the assignment fails.
```

```exercise
ts-ex-shapes
```

> [!SUMMARY]
> - Unions `A | B` and literal types (`"a" | "b"`) model alternatives precisely.
> - Narrow with `typeof`, `in`, `instanceof`, `Array.isArray` and equality checks.
> - Discriminated unions + `switch` give type-safe branches; `never` checks exhaustiveness.
