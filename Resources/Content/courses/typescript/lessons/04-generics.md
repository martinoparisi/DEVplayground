## The problem generics solve

A function returning the first element of an array should work for numbers, strings, users… and *keep* the element type:

```typescript
function first<T>(items: T[]): T | undefined {
  return items[0];
}

const n = first([3, 1, 2]);          // number | undefined
const s = first(["a", "b"]);         // string | undefined
console.log(n, s?.toUpperCase());
```

`T` is a **type parameter**: a placeholder filled in at each call, usually inferred from the arguments. Without generics you would need `any` (losing the type) or one function per type.

## Generic types

Types can have parameters too. You already use them: `Array<number>` is `number[]`, `Promise<string>` is a promise of a string.

```typescript
type ApiResult<T> =
  | { ok: true; data: T }
  | { ok: false; error: string };

function parsePort(text: string): ApiResult<number> {
  const port = Number(text);
  return Number.isInteger(port) && port > 0 && port < 65536
    ? { ok: true, data: port }
    : { ok: false, error: `invalid port: ${text}` };
}

for (const input of ["8080", "http"]) {
  const result = parsePort(input);
  console.log(result.ok ? `port ${result.data}` : result.error);
}
```

## Constraints

`T extends Something` restricts what `T` can be, so the function can rely on its properties:

```typescript
function longest<T extends { length: number }>(a: T, b: T): T {
  return a.length >= b.length ? a : b;
}

console.log(longest("apple", "fig"), longest([1, 2], [1, 2, 3]).length);
```

Combined with `keyof`, constraints let you write type-safe property access:

```typescript
function pluck<T, K extends keyof T>(items: T[], key: K): T[K][] {
  return items.map((item) => item[key]);
}

const users = [{ name: "Ada", age: 36 }, { name: "Linus", age: 21 }];
console.log(pluck(users, "name"), pluck(users, "age"));
```

`pluck(users, "email")` would not compile: `"email"` is not a key of the user type.

> [!TIP] Don't over-generify
> If a type parameter appears only once in a signature, it probably isn't needed. Generics are for relating types — input to output, one parameter to another.

```quiz id=ts-gen-q1 type=single skill=ts-generics
? What is the type of `first(["x", "y"])` for `function first<T>(items: T[]): T | undefined`?
- `any`
+ `string | undefined`
- `T`
- `string[]`
> `T` is inferred as `string` from the argument.
```

```quiz id=ts-gen-q2 type=single skill=ts-generics
? Why add `extends { length: number }` to a type parameter?
+ So the function body may use `.length` on values of that type
- To make the function faster
- To allow only arrays
> Constraints describe what the generic code is allowed to assume.
```

```quiz id=ts-gen-q3 type=fill skill=ts-generics
? Complete the signature so `key` must be a property name of `T`: `function get<T, K extends _____ T>(obj: T, key: K): T[K]`
= keyof
> `keyof T` is the union of T's property names.
```

```exercise
ts-ex-group-by
```

> [!SUMMARY]
> - Type parameters (`<T>`) relate inputs and outputs without losing type information.
> - Generic types (`ApiResult<T>`, `Promise<T>`) parameterise data structures.
> - Constrain with `extends`; combine with `keyof` for type-safe property access.
