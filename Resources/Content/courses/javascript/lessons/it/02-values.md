## const e let

Dichiara le variabili con `const` quando il nome si riferirà sempre allo stesso valore, e con `let` quando lo riassegnerai:

```javascript
const name = "Ada";
let score = 10;
score = score + 5;
console.log(name, score);
```

Riassegnare una `const` è un errore:

```javascript error
const year = 2026;
year = 2027;
```

> [!TIP] Parti da const
> Comincia con `const`; passa a `let` solo quando ti serve riassegnare. Così chi legge sa quali valori cambiano. Evita il vecchio `var`: ignora l'ambito di blocco e permette ridichiarazioni che confondono.

## Tipi primitivi

| Tipo | Esempi | Note |
|------|----------|-------|
| `number` | `42`, `3.14`, `-0`, `NaN` | Un solo tipo per interi e decimali |
| `string` | `"hi"`, `'hi'`, `` `hi` `` | Testo immutabile |
| `boolean` | `true`, `false` | In minuscolo |
| `undefined` | `undefined` | Una variabile dichiarata senza valore |
| `null` | `null` | «Nessun valore» voluto |
| `bigint` | `10n` | Interi di qualsiasi grandezza |

`typeof` riporta il tipo di un valore:

```javascript
console.log(typeof 42, typeof "42", typeof true, typeof undefined);
console.log(0.1 + 0.2);
console.log(7 / 2, Math.floor(7 / 2), 7 % 2);
```

I numeri sono float a 64 bit, quindi `7 / 2` vale `3.5` e l'arrotondamento in virgola mobile (`0.30000000000000004`) compare proprio come in Python.

## Template literal

Le stringhe tra backtick possono occupare più righe e incorporare espressioni con `${...}` — l'equivalente JavaScript delle f-string:

```javascript
const item = "coffee";
const price = 1.2;
const qty = 3;
console.log(`${qty} × ${item} = ${(price * qty).toFixed(2)} €`);
```

`toFixed(2)` formatta un numero con due decimali e restituisce una stringa.

## Uguaglianza: usa sempre ===

`==` converte i valori in un tipo comune prima di confrontarli, e questo porta a risultati sorprendenti. `===` (uguaglianza stretta) confronta valore **e** tipo:

```javascript
console.log(0 == "0", 0 === "0");
console.log("" == 0, "" === 0);
console.log(null == undefined, null === undefined);
console.log(NaN === NaN, Number.isNaN(NaN));
```

L'ultima riga mostra una stranezza famosa: `NaN` («not a number») non è uguale a niente, nemmeno a sé stesso — usa `Number.isNaN`.

```quiz id=js-val-q1 type=predict skill=js-basics
? Che cosa stampa?
~~~
console.log(1 == "1", 1 === "1", typeof ("5" * 2));
~~~
= true false number
> `==` converte "1" in 1. `*` (a differenza di `+`) converte le stringhe in numeri, quindi `"5" * 2` è il numero 10.
```

## Valori truthy e falsy

I valori falsy sono `false`, `0`, `""`, `null`, `undefined` e `NaN`; tutto il resto è truthy — compresi `"0"` e gli array vuoti `[]` (a differenza di Python!).

```javascript
const inputs = ["", "0", 0, [], null];
for (const value of inputs) {
  console.log(JSON.stringify(value), value ? "truthy" : "falsy");
}
```

```quiz id=js-val-q2 type=multiple skill=js-basics
? Quali valori sono truthy in JavaScript? Seleziona tutte le risposte corrette.
+ `"0"`
+ `[]`
- `0`
- `""`
- `null`
> Le stringhe non vuote e tutti gli array e gli oggetti sono truthy — anche quelli vuoti.
```

> [!MISTAKE] `const` significa legame costante, non valore congelato
> `const list = []; list.push(1);` è permesso: il nome si riferisce ancora allo stesso array, il cui contenuto è cambiato. È vietato solo `list = [...]`.

```quiz id=js-val-q3 type=single skill=js-basics
? Quale riga solleva un errore?
- `const a = [1]; a.push(2);`
+ `const b = 1; b += 1;`
- `let c = 1; c += 1;`
> `+=` riassegna `b`, e `const` lo vieta. Modificare l'array nella prima riga va bene.
```

```exercise
js-ex-fix-equality
```

> [!SUMMARY]
> - Usa `const` di default, `let` quando riassegni, mai `var`.
> - Tipi primitivi: number, string, boolean, undefined, null, bigint.
> - Template literal: `` `Total: ${x}` ``.
> - Confronta con `===`; gli array vuoti e `"0"` sono truthy.
