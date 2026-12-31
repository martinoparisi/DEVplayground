## Tipi unione e letterali

Un'**unione** `A | B` significa «A oppure B». I **tipi letterali** limitano un valore a costanti specifiche:

```typescript
type Status = "pending" | "shipped" | "delivered";

function badge(status: Status): string {
  return status === "delivered" ? "✓ " + status : status;
}

console.log(badge("shipped"), badge("delivered"));
```

`badge("sent")` non compilerebbe: `"sent"` non è uno dei valori ammessi. Questo elimina intere categorie di errori di battitura nelle stringhe.

## Restringimento

Con un'unione puoi usare solo ciò che hanno in comune tutti i membri. I controlli dentro `if`/`switch` **restringono** il tipo in quel ramo:

```typescript
function formatId(id: number | string): string {
  if (typeof id === "number") {
    return id.toFixed(0).padStart(6, "0");   // id: number here
  }
  return id.toUpperCase();                   // id: string here
}

console.log(formatId(42), formatId("ab12"));
```

Altri strumenti di restringimento: `Array.isArray(x)`, `x instanceof Date`, `"prop" in x`, i controlli di verità e i confronti con i letterali.

## Unioni discriminate

Dai a ogni membro di un'unione una proprietà letterale comune — il **discriminante** — e fai uno `switch` su di essa:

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

Dentro `case "circle"`, TypeScript sa che `shape` ha `radius`. Questo schema modella con precisione risposte delle API, eventi e macchine a stati.

## Esaustività con never

`never` è il tipo senza valori. Assegnargli qualcosa in un ramo `default` fa protestare TypeScript quando un nuovo membro dell'unione non è gestito:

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

Aggiungi `"blinking"` a `Light` e il controllore indica subito il ramo `default`.

```quiz id=ts-union-q1 type=single skill=ts-unions
? Dentro `if (typeof v === "string") { ... }` con `v: string | number`, qual è il tipo di `v`?
+ `string`
- `string | number`
- `unknown`
> Il controllo typeof restringe l'unione in quel ramo.
```

```quiz id=ts-union-q2 type=single skill=ts-unions
? Qual è il vantaggio principale di una proprietà discriminante come `kind`?
+ `switch (x.kind)` restringe automaticamente ogni ramo al membro giusto
- Rende gli oggetti più piccoli
- È obbligatoria per le interface
> Ogni caso sa esattamente quali proprietà esistono.
```

```quiz id=ts-union-q3 type=truefalse skill=ts-unions
? Assegnare un valore a una variabile di tipo `never` compila solo se prima sono stati gestiti tutti i casi.
= true
> Se resta un qualsiasi membro dell'unione, il valore non è `never` e l'assegnazione fallisce.
```

```exercise
ts-ex-shapes
```

> [!SUMMARY]
> - Le unioni `A | B` e i tipi letterali (`"a" | "b"`) modellano con precisione le alternative.
> - Restringi con `typeof`, `in`, `instanceof`, `Array.isArray` e i confronti di uguaglianza.
> - Unioni discriminate + `switch` danno rami sicuri per i tipi; `never` verifica l'esaustività.
