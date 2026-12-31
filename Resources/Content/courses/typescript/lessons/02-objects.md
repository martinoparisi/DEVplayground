## Describing object shapes

An **interface** names the shape of an object:

```typescript
interface User {
  id: number;
  name: string;
  email?: string;          // optional
  readonly createdAt: Date; // cannot be reassigned
}

const ada: User = { id: 1, name: "Ada", createdAt: new Date("2025-01-12") };

function label(user: User): string {
  return user.email ? `${user.name} <${user.email}>` : user.name;
}

console.log(label(ada), label({ ...ada, email: "ada@example.com" }));
```

- `email?:` may be missing; its type is `string | undefined`, so you must check it before using it.
- `readonly` prevents reassignment: `ada.createdAt = new Date()` is an error.

TypeScript also catches typos in object literals:

```typescript error
interface Point { x: number; y: number }
const p: Point = { x: 1, y: 2, z: 3 };
console.log(p);
```

`Object literal may only specify known properties, and 'z' does not exist in type 'Point'`.

## Type aliases

`type` gives a name to **any** type, not only objects:

```typescript
type ID = number | string;
type Point = { x: number; y: number };
type Handler = (event: string) => void;

const origin: Point = { x: 0, y: 0 };
const ids: ID[] = [1, "a7"];
const log: Handler = (e) => console.log("event:", e);
log(`origin at ${origin.x},${origin.y}; ${ids.length} ids`);
```

Interfaces and object type aliases are largely interchangeable. A common convention: `interface` for object shapes that may be extended, `type` for unions, functions and everything else.

## Extending

```typescript
interface Animal { name: string }
interface Dog extends Animal { breed: string }

type Timestamped = { createdAt: Date };
type Post = { title: string } & Timestamped;   // intersection

const rex: Dog = { name: "Rex", breed: "Beagle" };
const post: Post = { title: "Hello", createdAt: new Date(0) };
console.log(rex.name, rex.breed, post.title, post.createdAt.getTime());
```

## Structural typing

TypeScript compares types by **structure**, not by name. Any object with the required properties fits:

```typescript
interface Named { name: string }

function greet(thing: Named) {
  return `Hello, ${thing.name}`;
}

const city = { name: "Rome", population: 2_800_000 };
console.log(greet(city));
```

`city` was never declared as `Named`, but it has a `name: string`, so it is accepted. (The extra-property check above only applies to object literals written directly in place.)

```quiz id=ts-obj-q1 type=single skill=ts-objects
? `interface A { x: number }`. Is `{ x: 1, y: 2 }` stored in a variable `v` (without annotation) assignable to a parameter of type `A`?
+ Yes — it has the required `x: number`
- No — `y` is not declared in `A`
> Structural typing: extra properties are fine when the value comes from a variable.
```

```quiz id=ts-obj-q2 type=multiple skill=ts-objects
? Given `interface Item { readonly id: number; note?: string }`, which are errors? Select all that apply.
+ `item.id = 5`
- `const i: Item = { id: 1 }`
+ `item.note.length` (without checking)
> `readonly` forbids reassignment; an optional property may be undefined and must be checked.
```

```quiz id=ts-obj-q3 type=fill skill=ts-objects
? Complete: `interface Admin ______ User { permissions: string[] }`
= extends
> Interfaces inherit members with `extends`.
```

> [!SUMMARY]
> - `interface` / `type` describe object shapes; `?` marks optional, `readonly` forbids reassignment.
> - `type` can name any type (unions, functions…); combine with `extends` or `&`.
> - Compatibility is structural: shape matters, not names.
