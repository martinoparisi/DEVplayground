## Deriving types from types

Instead of writing near-duplicate types by hand, derive them. TypeScript ships **utility types**:

```typescript
interface Product {
  id: number;
  name: string;
  price: number;
  stock: number;
}

type ProductUpdate = Partial<Omit<Product, "id">>;  // every field optional, no id
type ProductCard = Pick<Product, "name" | "price">;
type StockByName = Record<string, number>;

function applyUpdate(product: Product, update: ProductUpdate): Product {
  return { ...product, ...update };
}

const lamp: Product = { id: 9, name: "Desk lamp", price: 24, stock: 35 };
const card: ProductCard = { name: lamp.name, price: lamp.price };
const stock: StockByName = { [lamp.name]: lamp.stock };
console.log(applyUpdate(lamp, { price: 19.9 }).price, card, stock);
```

| Utility | Result |
|---------|--------|
| `Partial<T>` | All properties optional |
| `Required<T>` | All properties required |
| `Readonly<T>` | All properties readonly |
| `Pick<T, K>` | Only properties `K` |
| `Omit<T, K>` | All properties except `K` |
| `Record<K, V>` | Object with keys `K` and values `V` |
| `ReturnType<F>` | The return type of function type `F` |

When `Product` changes, every derived type follows automatically.

## keyof and indexed access

```typescript
interface Settings { theme: "light" | "dark"; fontSize: number; autosave: boolean }

type SettingKey = keyof Settings;              // "theme" | "fontSize" | "autosave"
type Theme = Settings["theme"];               // "light" | "dark"

function setting<K extends SettingKey>(s: Settings, key: K): Settings[K] {
  return s[key];
}

const s: Settings = { theme: "dark", fontSize: 13, autosave: true };
const theme: Theme = setting(s, "theme");
console.log(theme, setting(s, "fontSize") + 1);
```

## Enums vs literal unions

TypeScript has `enum`, but modern code usually prefers a literal union or a `const` object with `as const`, which produce no extra runtime code and work naturally with JSON:

```typescript
const Roles = ["viewer", "editor", "admin"] as const;
type Role = (typeof Roles)[number];   // "viewer" | "editor" | "admin"

function canEdit(role: Role): boolean {
  return role === "editor" || role === "admin";
}

console.log(Roles.map((r) => `${r}:${canEdit(r)}`).join(" "));
```

`as const` makes the array readonly and keeps each element's literal type, so the union is derived from the single list of values — one source of truth for both runtime and types.

```quiz id=ts-util-q1 type=single skill=ts-utility
? Which type describes an object that may contain any subset of `User`'s properties?
+ `Partial<User>`
- `Pick<User>`
- `Record<User>`
- `Required<User>`
> Partial makes every property optional.
```

```quiz id=ts-util-q2 type=single skill=ts-utility
? `type T = Omit<{ a: 1; b: 2; c: 3 }, "b">` is equivalent to…
+ `{ a: 1; c: 3 }`
- `{ b: 2 }`
- `{ a?: 1; c?: 3 }`
> Omit removes the listed keys.
```

```quiz id=ts-util-q3 type=fill skill=ts-utility
? Fill in the assertion that keeps literal types: `const sizes = ["s", "m", "l"] as _____;`
= const
> `as const` produces `readonly ["s", "m", "l"]`.
```

```exercise
ts-ex-update-user
```

> [!SUMMARY]
> - Derive types with `Partial`, `Pick`, `Omit`, `Record`, `Readonly`, `ReturnType`.
> - `keyof T` gives property names; `T[K]` gives property types.
> - Prefer literal unions / `as const` arrays to enums for simple sets of values.
