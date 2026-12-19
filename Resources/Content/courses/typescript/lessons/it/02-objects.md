## Descrivere la forma degli oggetti

Un'**interface** dà un nome alla forma di un oggetto:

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

- `email?:` può mancare; il suo tipo è `string | undefined`, quindi devi controllarla prima di usarla.
- `readonly` impedisce la riassegnazione: `ada.createdAt = new Date()` è un errore.

TypeScript trova anche gli errori di battitura negli oggetti letterali:

```typescript error
interface Point { x: number; y: number }
const p: Point = { x: 1, y: 2, z: 3 };
console.log(p);
```

`Object literal may only specify known properties, and 'z' does not exist in type 'Point'`.

## Alias di tipo

`type` dà un nome a **qualsiasi** tipo, non solo agli oggetti:

```typescript
type ID = number | string;
type Point = { x: number; y: number };
type Handler = (event: string) => void;

const origin: Point = { x: 0, y: 0 };
const ids: ID[] = [1, "a7"];
const log: Handler = (e) => console.log("event:", e);
log(`origin at ${origin.x},${origin.y}; ${ids.length} ids`);
```

Interface e alias di tipi oggetto sono in gran parte intercambiabili. Una convenzione comune: `interface` per le forme di oggetti che potrebbero essere estese, `type` per unioni, funzioni e tutto il resto.

## Estendere

```typescript
interface Animal { name: string }
interface Dog extends Animal { breed: string }

type Timestamped = { createdAt: Date };
type Post = { title: string } & Timestamped;   // intersection

const rex: Dog = { name: "Rex", breed: "Beagle" };
const post: Post = { title: "Hello", createdAt: new Date(0) };
console.log(rex.name, rex.breed, post.title, post.createdAt.getTime());
```

## Tipizzazione strutturale

TypeScript confronta i tipi per **struttura**, non per nome. Qualsiasi oggetto con le proprietà richieste va bene:

```typescript
interface Named { name: string }

function greet(thing: Named) {
  return `Hello, ${thing.name}`;
}

const city = { name: "Rome", population: 2_800_000 };
console.log(greet(city));
```

`city` non è mai stato dichiarato come `Named`, ma ha un `name: string`, quindi viene accettato. (Il controllo sulle proprietà in più visto sopra vale solo per gli oggetti letterali scritti direttamente sul posto.)

```quiz id=ts-obj-q1 type=single skill=ts-objects
? `interface A { x: number }`. `{ x: 1, y: 2 }` memorizzato in una variabile `v` (senza annotazione) è assegnabile a un parametro di tipo `A`?
+ Sì — ha la `x: number` richiesta
- No — `y` non è dichiarata in `A`
> Tipizzazione strutturale: le proprietà in più vanno bene quando il valore arriva da una variabile.
```

```quiz id=ts-obj-q2 type=multiple skill=ts-objects
? Dato `interface Item { readonly id: number; note?: string }`, quali sono errori? Seleziona tutte le risposte corrette.
+ `item.id = 5`
- `const i: Item = { id: 1 }`
+ `item.note.length` (senza controllo)
> `readonly` vieta la riassegnazione; una proprietà facoltativa può essere undefined e va controllata.
```

```quiz id=ts-obj-q3 type=fill skill=ts-objects
? Completa: `interface Admin ______ User { permissions: string[] }`
= extends
> Le interface ereditano i membri con `extends`.
```

> [!SUMMARY]
> - `interface` / `type` descrivono la forma degli oggetti; `?` segna i facoltativi, `readonly` vieta la riassegnazione.
> - `type` può dare un nome a qualsiasi tipo (unioni, funzioni…); combina con `extends` o `&`.
> - La compatibilità è strutturale: conta la forma, non i nomi.
