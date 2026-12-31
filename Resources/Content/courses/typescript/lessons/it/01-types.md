## Perché i tipi

JavaScript scopre che `user.nmae` è undefined, o che è stato passato un numero dove serviva una stringa, solo **mentre il programma gira** — a volte in produzione. TypeScript aggiunge i **tipi statici**: un controllore legge il codice prima che venga eseguito e segnala questi errori nell'editor. Poi i tipi vengono cancellati, e resta JavaScript normale.

In Dev Playground, TypeScript gira con **Deno**, che prima controlla i tipi. Un errore di tipo ferma il programma prima che parta — proprio come un errore di compilazione:

```typescript error
function shout(message: string): string {
  return message.toUpperCase() + "!";
}

console.log(shout(42));
```

Il controllore segnala `Argument of type 'number' is not assignable to parameter of type 'string'`. Correggi la chiamata in `shout("hello")` ed eseguilo di nuovo.

## Annotazioni

Le annotazioni seguono i due punti: `nome: Tipo`.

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

- `number[]` è un array di numeri; `[string, number]` è una **tupla** con posizioni fisse.
- I parametri delle funzioni andrebbero sempre annotati; il tipo di ritorno è facoltativo, ma documenta l'intenzione e trova errori dentro la funzione.

## Inferenza

Non serve annotare tutto. TypeScript **deduce** i tipi dai valori:

```typescript
const language = "TypeScript";   // inferred: string ("TypeScript" for a const)
let total = 10;                  // inferred: number
const tags = ["web", "types"];   // inferred: string[]
const doubled = tags.map((t) => t.length * 2); // number[]
console.log(language, total, doubled);
```

Regola pratica: annota i **parametri** delle funzioni e le API pubbliche; lascia all'inferenza le variabili locali.

```quiz id=ts-types-q1 type=single skill=ts-basics
? Qual è il tipo dedotto di `const ids = [1, 2, 3];`?
- `any[]`
+ `number[]`
- `[1, 2, 3]`
- `unknown`
> Gli array letterali di numeri vengono dedotti come `number[]`.
```

## any e unknown

`any` disattiva il controllo per un valore — vale tutto, e gli errori passano. Anche `unknown` accetta qualsiasi valore, ma devi **verificare** che cosa sia prima di usarlo:

```typescript
function describe(value: unknown): string {
  if (typeof value === "string") return `text of length ${value.length}`;
  if (typeof value === "number") return `number ${value.toFixed(1)}`;
  return "something else";
}

console.log(describe("hello"), "|", describe(3.14159), "|", describe(null));
```

Usa `unknown` per i dati che arrivano dall'esterno (JSON, input dell'utente) e restringilo; evita `any`.

> [!MISTAKE] Zittire gli errori con any
> Scrivere `as any` per far sparire un errore nasconde il bug invece di correggerlo. Scopri perché i tipi non concordano.

```quiz id=ts-types-q2 type=single skill=ts-basics
? Perché `unknown` è più sicuro di `any`?
+ Devi restringere un valore `unknown` prima di usarlo
- I valori `unknown` vengono controllati automaticamente a runtime
- `unknown` accetta solo stringhe
> TypeScript rifiuta `value.length` su `unknown` finché non dimostri che è una stringa (o un array).
```

```quiz id=ts-types-q3 type=truefalse skill=ts-basics
? I tipi di TypeScript esistono a runtime e si possono esaminare con `typeof`.
= false
> I tipi vengono cancellati dopo il controllo. `typeof` a runtime è l'operatore di JavaScript e conosce solo i tipi JS come "string" o "object".
```

```exercise
ts-ex-fix-types
```

> [!SUMMARY]
> - TypeScript controlla i tipi prima dell'esecuzione e viene ridotto a JavaScript.
> - Annota parametri (`name: string`), array (`number[]`), tuple (`[string, number]`).
> - Lascia all'inferenza le variabili locali ovvie.
> - Usa `unknown` + restringimento per i dati non fidati; evita `any`.
