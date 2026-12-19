## Ricavare tipi da altri tipi

Invece di scrivere a mano tipi quasi duplicati, ricavali. TypeScript include dei **tipi di utilità**:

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

| Utilità | Risultato |
|---------|--------|
| `Partial<T>` | Tutte le proprietà facoltative |
| `Required<T>` | Tutte le proprietà obbligatorie |
| `Readonly<T>` | Tutte le proprietà readonly |
| `Pick<T, K>` | Solo le proprietà `K` |
| `Omit<T, K>` | Tutte le proprietà tranne `K` |
| `Record<K, V>` | Oggetto con chiavi `K` e valori `V` |
| `ReturnType<F>` | Il tipo di ritorno del tipo funzione `F` |

Quando `Product` cambia, ogni tipo ricavato lo segue automaticamente.

## keyof e accesso indicizzato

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

## Enum contro unioni di letterali

TypeScript ha `enum`, ma il codice moderno di solito preferisce un'unione di letterali o un oggetto `const` con `as const`, che non producono codice aggiuntivo a runtime e funzionano in modo naturale con il JSON:

```typescript
const Roles = ["viewer", "editor", "admin"] as const;
type Role = (typeof Roles)[number];   // "viewer" | "editor" | "admin"

function canEdit(role: Role): boolean {
  return role === "editor" || role === "admin";
}

console.log(Roles.map((r) => `${r}:${canEdit(r)}`).join(" "));
```

`as const` rende l'array readonly e mantiene il tipo letterale di ogni elemento, quindi l'unione viene ricavata dall'unica lista di valori — una sola fonte di verità sia per il runtime sia per i tipi.

```quiz id=ts-util-q1 type=single skill=ts-utility
? Quale tipo descrive un oggetto che può contenere un sottoinsieme qualsiasi delle proprietà di `User`?
+ `Partial<User>`
- `Pick<User>`
- `Record<User>`
- `Required<User>`
> Partial rende facoltativa ogni proprietà.
```

```quiz id=ts-util-q2 type=single skill=ts-utility
? `type T = Omit<{ a: 1; b: 2; c: 3 }, "b">` equivale a…
+ `{ a: 1; c: 3 }`
- `{ b: 2 }`
- `{ a?: 1; c?: 3 }`
> Omit toglie le chiavi elencate.
```

```quiz id=ts-util-q3 type=fill skill=ts-utility
? Completa l'asserzione che mantiene i tipi letterali: `const sizes = ["s", "m", "l"] as _____;`
= const
> `as const` produce `readonly ["s", "m", "l"]`.
```

```exercise
ts-ex-update-user
```

> [!SUMMARY]
> - Ricava i tipi con `Partial`, `Pick`, `Omit`, `Record`, `Readonly`, `ReturnType`.
> - `keyof T` dà i nomi delle proprietà; `T[K]` dà i tipi delle proprietà.
> - Per insiemi semplici di valori preferisci unioni di letterali / array `as const` agli enum.
