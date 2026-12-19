## Il problema che risolvono i generics

Una funzione che restituisce il primo elemento di un array dovrebbe funzionare per numeri, stringhe, utenti… e *mantenere* il tipo dell'elemento:

```typescript
function first<T>(items: T[]): T | undefined {
  return items[0];
}

const n = first([3, 1, 2]);          // number | undefined
const s = first(["a", "b"]);         // string | undefined
console.log(n, s?.toUpperCase());
```

`T` è un **parametro di tipo**: un segnaposto riempito a ogni chiamata, di solito dedotto dagli argomenti. Senza generics servirebbe `any` (perdendo il tipo) oppure una funzione per ogni tipo.

## Tipi generici

Anche i tipi possono avere parametri. Li usi già: `Array<number>` è `number[]`, `Promise<string>` è una promise di una stringa.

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

## Vincoli

`T extends Qualcosa` limita ciò che `T` può essere, così la funzione può contare sulle sue proprietà:

```typescript
function longest<T extends { length: number }>(a: T, b: T): T {
  return a.length >= b.length ? a : b;
}

console.log(longest("apple", "fig"), longest([1, 2], [1, 2, 3]).length);
```

Insieme a `keyof`, i vincoli permettono di scrivere accessi alle proprietà sicuri per i tipi:

```typescript
function pluck<T, K extends keyof T>(items: T[], key: K): T[K][] {
  return items.map((item) => item[key]);
}

const users = [{ name: "Ada", age: 36 }, { name: "Linus", age: 21 }];
console.log(pluck(users, "name"), pluck(users, "age"));
```

`pluck(users, "email")` non compilerebbe: `"email"` non è una chiave del tipo utente.

> [!TIP] Non esagerare con i generics
> Se un parametro di tipo compare una sola volta in una firma, probabilmente non serve. I generics servono a mettere in relazione i tipi — input con output, un parametro con un altro.

```quiz id=ts-gen-q1 type=single skill=ts-generics
? Qual è il tipo di `first(["x", "y"])` per `function first<T>(items: T[]): T | undefined`?
- `any`
+ `string | undefined`
- `T`
- `string[]`
> `T` viene dedotto come `string` dall'argomento.
```

```quiz id=ts-gen-q2 type=single skill=ts-generics
? Perché aggiungere `extends { length: number }` a un parametro di tipo?
+ Perché il corpo della funzione possa usare `.length` sui valori di quel tipo
- Per rendere la funzione più veloce
- Per ammettere solo array
> I vincoli descrivono ciò che il codice generico può dare per scontato.
```

```quiz id=ts-gen-q3 type=fill skill=ts-generics
? Completa la firma in modo che `key` debba essere un nome di proprietà di `T`: `function get<T, K extends _____ T>(obj: T, key: K): T[K]`
= keyof
> `keyof T` è l'unione dei nomi delle proprietà di T.
```

```exercise
ts-ex-group-by
```

> [!SUMMARY]
> - I parametri di tipo (`<T>`) mettono in relazione input e output senza perdere informazioni sui tipi.
> - I tipi generici (`ApiResult<T>`, `Promise<T>`) parametrizzano le strutture dati.
> - Vincola con `extends`; combina con `keyof` per accessi alle proprietà sicuri per i tipi.
