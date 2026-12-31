## Dichiarare funzioni

```javascript
function greet(name) {
  return `Hello, ${name}!`;
}

console.log(greet("Ada"));
console.log(greet());
```

Chiamare una funzione con meno argomenti dei parametri è permesso: quelli mancanti sono `undefined`, quindi la seconda chiamata stampa `Hello, undefined!`. I **parametri predefiniti** risolvono il problema:

```javascript
function greet(name = "stranger") {
  return `Hello, ${name}!`;
}
console.log(greet(), greet("Grace"));
```

## Arrow function

Le arrow function sono una sintassi compatta, ideale per le funzioni brevi passate ad altre funzioni:

```javascript
const square = (n) => n * n;
const add = (a, b) => a + b;
const describe = (user) => {
  const status = user.active ? "active" : "inactive";
  return `${user.name} (${status})`;
};

console.log(square(7), add(2, 3), describe({ name: "Linus", active: true }));
```

Con una sola espressione dopo `=>`, il suo valore viene restituito implicitamente. Con le graffe serve un `return` esplicito.

> [!MISTAKE] Le graffe inghiottono il valore restituito
> `const square = n => { n * n };` restituisce `undefined`: le graffe ne fanno un blocco, e il blocco non ha `return`. Scrivi `n => n * n` oppure `n => { return n * n; }`.

```quiz id=js-fn-q1 type=predict skill=js-functions
? Che cosa stampa?
~~~
const a = x => x + 1;
const b = x => { x + 1 };
console.log(a(1), b(1));
~~~
= 2 undefined
> Il corpo di `b` è un blocco senza `return`, quindi restituisce `undefined`.
```

## Le funzioni sono valori

Le funzioni si possono memorizzare in variabili, passare come argomenti e restituire da altre funzioni. Una funzione che riceve o restituisce una funzione si chiama **funzione di ordine superiore**:

```javascript
function applyTwice(fn, value) {
  return fn(fn(value));
}

console.log(applyTwice((x) => x * 3, 2));
console.log(applyTwice((s) => s + "!", "hey"));

const operations = { add: (a, b) => a + b, mul: (a, b) => a * b };
console.log(operations.mul(6, 7));
```

È la base dei metodi degli array (`map`, `filter`), dei gestori di eventi e delle callback.

## Parametri rest

`...args` raccoglie un numero qualsiasi di argomenti in un array:

```javascript
function sum(...numbers) {
  let total = 0;
  for (const n of numbers) total += n;
  return total;
}
console.log(sum(), sum(1, 2), sum(1, 2, 3, 4));
```

```quiz id=js-fn-q2 type=single skill=js-functions
? Che cosa restituisce `greet()` con `function greet(name) { return "Hi " + name; }`?
- Un errore
+ `"Hi undefined"`
- `"Hi "`
- `"Hi null"`
> Gli argomenti mancanti sono `undefined`, e la concatenazione di stringhe lo trasforma nel testo "undefined".
```

```quiz id=js-fn-q3 type=predict skill=js-functions
? Che cosa stampa?
~~~
const compose = (f, g) => x => f(g(x));
const inc = n => n + 1;
const dbl = n => n * 2;
console.log(compose(inc, dbl)(5), compose(dbl, inc)(5));
~~~
= 11 12
> `compose(f, g)(x)` applica prima `g`: inc(dbl(5)) = 11 e dbl(inc(5)) = 12.
```

```exercise
js-ex-greeting
```

> [!SUMMARY]
> - Dichiara con `function name(params) { ... }` oppure `const name = (params) => expr`.
> - Gli argomenti mancanti sono `undefined`; usa i parametri predefiniti.
> - Le arrow function con le graffe richiedono un `return` esplicito.
> - Le funzioni sono valori: passale, restituiscile, memorizzale.
