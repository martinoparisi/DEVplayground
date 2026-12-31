## const and let

Declare variables with `const` when the name will always refer to the same value, and `let` when you will reassign it:

```javascript
const name = "Ada";
let score = 10;
score = score + 5;
console.log(name, score);
```

Reassigning a `const` is an error:

```javascript error
const year = 2026;
year = 2027;
```

> [!TIP] Default to const
> Start with `const`; switch to `let` only when you need reassignment. Readers then know which values change. Avoid the old `var`: it ignores block scope and allows confusing redeclarations.

## Primitive types

| Type | Examples | Notes |
|------|----------|-------|
| `number` | `42`, `3.14`, `-0`, `NaN` | One type for integers and decimals |
| `string` | `"hi"`, `'hi'`, `` `hi` `` | Immutable text |
| `boolean` | `true`, `false` | Lowercase |
| `undefined` | `undefined` | A variable declared without a value |
| `null` | `null` | Deliberately "no value" |
| `bigint` | `10n` | Arbitrary-size integers |

`typeof` reports a value's type:

```javascript
console.log(typeof 42, typeof "42", typeof true, typeof undefined);
console.log(0.1 + 0.2);
console.log(7 / 2, Math.floor(7 / 2), 7 % 2);
```

Numbers are 64-bit floats, so `7 / 2` is `3.5` and floating-point rounding (`0.30000000000000004`) appears just as in Python.

## Template literals

Backtick strings can span lines and embed expressions with `${...}` — the JavaScript equivalent of f-strings:

```javascript
const item = "coffee";
const price = 1.2;
const qty = 3;
console.log(`${qty} × ${item} = ${(price * qty).toFixed(2)} €`);
```

`toFixed(2)` formats a number with two decimals and returns a string.

## Equality: always use ===

`==` converts values to a common type before comparing, which leads to surprising results. `===` (strict equality) compares value **and** type:

```javascript
console.log(0 == "0", 0 === "0");
console.log("" == 0, "" === 0);
console.log(null == undefined, null === undefined);
console.log(NaN === NaN, Number.isNaN(NaN));
```

The last line shows a famous quirk: `NaN` ("not a number") is not equal to anything, including itself — use `Number.isNaN`.

```quiz id=js-val-q1 type=predict skill=js-basics
? What does this print?
~~~
console.log(1 == "1", 1 === "1", typeof ("5" * 2));
~~~
= true false number
> `==` coerces "1" to 1. `*` (unlike `+`) converts strings to numbers, so `"5" * 2` is the number 10.
```

## Truthy and falsy

Falsy values are `false`, `0`, `""`, `null`, `undefined` and `NaN`; everything else is truthy — including `"0"` and empty arrays `[]` (unlike Python!).

```javascript
const inputs = ["", "0", 0, [], null];
for (const value of inputs) {
  console.log(JSON.stringify(value), value ? "truthy" : "falsy");
}
```

```quiz id=js-val-q2 type=multiple skill=js-basics
? Which values are truthy in JavaScript? Select all that apply.
+ `"0"`
+ `[]`
- `0`
- `""`
- `null`
> Non-empty strings and all arrays and objects are truthy — even empty ones.
```

> [!MISTAKE] `const` means constant binding, not frozen value
> `const list = []; list.push(1);` is allowed: the name still refers to the same array, whose contents changed. Only `list = [...]` is forbidden.

```quiz id=js-val-q3 type=single skill=js-basics
? Which line throws an error?
- `const a = [1]; a.push(2);`
+ `const b = 1; b += 1;`
- `let c = 1; c += 1;`
> `+=` reassigns `b`, which `const` forbids. Mutating the array in the first line is fine.
```

```exercise
js-ex-fix-equality
```

> [!SUMMARY]
> - Use `const` by default, `let` when reassigning, never `var`.
> - Primitive types: number, string, boolean, undefined, null, bigint.
> - Template literals: `` `Total: ${x}` ``.
> - Compare with `===`; empty arrays and `"0"` are truthy.
