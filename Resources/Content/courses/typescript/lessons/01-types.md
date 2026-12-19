## Why types

JavaScript only discovers that `user.nmae` is undefined, or that a number was passed where a string was expected, **while the program runs** — sometimes in production. TypeScript adds **static types**: a checker reads your code before it runs and reports these mistakes in the editor. The types are then erased, leaving plain JavaScript.

In Dev Playground, TypeScript runs with **Deno**, which type-checks first. A type error stops the program before it starts — just like a compile error:

```typescript error
function shout(message: string): string {
  return message.toUpperCase() + "!";
}

console.log(shout(42));
```

The checker reports `Argument of type 'number' is not assignable to parameter of type 'string'`. Fix the call to `shout("hello")` and run it again.

## Annotations

Annotations follow a colon: `name: Type`.

```typescript
let count: number = 0;
const title: string = "TypeScript";
const done: boolean = false;
const scores: number[] = [92, 78, 85];
const pair: [string, number] = ["Ada", 36];

function average(values: number[]): number {
  return values.reduce((a, b) => a + b, 0) / values.length;
}

count += 1;
console.log(title, count, done, average(scores), pair[0]);
```

- `number[]` is an array of numbers; `[string, number]` is a **tuple** with fixed positions.
- Function parameters should always be annotated; the return type is optional but documents intent and catches mistakes inside the function.

## Inference

You don't need to annotate everything. TypeScript **infers** types from values:

```typescript
const language = "TypeScript";   // inferred: string ("TypeScript" for a const)
let total = 10;                  // inferred: number
const tags = ["web", "types"];   // inferred: string[]
const doubled = tags.map((t) => t.length * 2); // number[]
console.log(language, total, doubled);
```

Hover-free rule of thumb: annotate function **parameters** and public APIs; let inference handle local variables.

```quiz id=ts-types-q1 type=single skill=ts-basics
? What is the inferred type of `const ids = [1, 2, 3];`?
- `any[]`
+ `number[]`
- `[1, 2, 3]`
- `unknown`
> Array literals of numbers infer `number[]`.
```

## any and unknown

`any` switches checking off for a value — anything goes, and mistakes slip through. `unknown` also accepts any value, but you must **check** what it is before using it:

```typescript
function describe(value: unknown): string {
  if (typeof value === "string") return `text of length ${value.length}`;
  if (typeof value === "number") return `number ${value.toFixed(1)}`;
  return "something else";
}

console.log(describe("hello"), "|", describe(3.14159), "|", describe(null));
```

Use `unknown` for data from outside (JSON, user input) and narrow it; avoid `any`.

> [!MISTAKE] Silencing errors with any
> Writing `as any` to make an error disappear hides the bug instead of fixing it. Find out why the types disagree.

```quiz id=ts-types-q2 type=single skill=ts-basics
? Why is `unknown` safer than `any`?
+ You must narrow an `unknown` value before using it
- `unknown` values are checked at runtime automatically
- `unknown` only accepts strings
> TypeScript refuses `value.length` on `unknown` until you prove it's a string (or array).
```

```quiz id=ts-types-q3 type=truefalse skill=ts-basics
? TypeScript types exist at runtime and can be inspected with `typeof`.
= false
> Types are erased after checking. `typeof` at runtime is JavaScript's operator and only knows JS types like "string" or "object".
```

```exercise
ts-ex-fix-types
```

> [!SUMMARY]
> - TypeScript checks types before running and is erased to JavaScript.
> - Annotate parameters (`name: string`), arrays (`number[]`), tuples (`[string, number]`).
> - Let inference handle obvious local variables.
> - Use `unknown` + narrowing for untrusted data; avoid `any`.
