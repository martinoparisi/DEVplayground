## Array

Un array è una lista ordinata di valori, indicizzata da 0:

```javascript
const langs = ["Python", "JavaScript", "SQL"];
console.log(langs[0], langs.length, langs.at(-1));
langs.push("Git");
console.log(langs.includes("SQL"), langs.indexOf("Git"));
for (const lang of langs) console.log("-", lang);
```

`for...of` itera sui **valori**. (Il cugino `for...in` itera su chiavi/indici come stringhe — evitalo con gli array.)

## map, filter, reduce

Questi tre metodi sostituiscono la maggior parte dei cicli scritti a mano. Nessuno modifica l'array originale.

```javascript
const prices = [12, 5, 30, 8];

const withVat = prices.map((p) => p * 1.22);
const cheap = prices.filter((p) => p < 10);
const total = prices.reduce((sum, p) => sum + p, 0);

console.log(withVat.map((p) => p.toFixed(2)));
console.log(cheap, total);
```

- `map(fn)` → un nuovo array della stessa lunghezza, con ogni elemento trasformato.
- `filter(fn)` → un nuovo array con gli elementi per cui `fn` restituisce un valore truthy.
- `reduce(fn, initial)` → un singolo valore; `fn(accumulator, item)` restituisce l'accumulatore successivo. Passa sempre un valore iniziale.

Si concatenano in modo naturale:

```javascript
const orders = [
  { item: "book", price: 18, qty: 2 },
  { item: "pen", price: 2, qty: 10 },
  { item: "lamp", price: 35, qty: 1 },
];
const bigLineTotals = orders
  .map((o) => o.price * o.qty)
  .filter((amount) => amount > 20);
console.log(bigLineTotals);
```

```quiz id=js-arr-q1 type=predict skill=js-arrays
? Che cosa stampa?
~~~
const nums = [1, 2, 3, 4, 5];
const result = nums.filter(n => n % 2 === 1).map(n => n * 10).reduce((a, b) => a + b, 0);
console.log(result);
~~~
= 90
> Numeri dispari 1, 3, 5 → 10, 30, 50 → somma 90.
```

## Cercare

```javascript
const users = [
  { id: 1, name: "Ada", admin: true },
  { id: 2, name: "Bob", admin: false },
];
console.log(users.find((u) => u.id === 2).name);
console.log(users.some((u) => u.admin), users.every((u) => u.admin));
console.log(users.findIndex((u) => u.name === "Zed"));
```

`find` restituisce la prima corrispondenza oppure `undefined`; `some`/`every` rispondono a domande sì/no.

## Ordinare richiede una funzione di confronto

`sort` modifica l'array sul posto e, di default, confronta gli elementi **come stringhe**:

```javascript
const values = [10, 9, 100, 1];
console.log([...values].sort());
console.log([...values].sort((a, b) => a - b));
```

La funzione di confronto restituisce un numero negativo se `a` deve venire prima, positivo se deve venire prima `b`. `[...values]` copia prima l'array, così l'originale resta intatto.

> [!MISTAKE] Ordinare numeri senza funzione di confronto
> `[10, 9, 100, 1].sort()` dà `[1, 10, 100, 9]` perché come testo "100" < "9". Per i numeri passa sempre `(a, b) => a - b`.

## Spread e destrutturazione

```javascript
const first = [1, 2];
const second = [3, 4];
const all = [...first, ...second, 5];
const [head, next, ...rest] = all;
console.log(all, head, next, rest);
```

```quiz id=js-arr-q2 type=single skill=js-arrays
? Quale metodo usi per ottenere il primo utente chiamato "Ada"?
- `filter`
+ `find`
- `map`
- `reduce`
> `find` si ferma alla prima corrispondenza e restituisce quell'elemento; `filter` restituisce un array con tutte le corrispondenze.
```

```quiz id=js-arr-q3 type=predict skill=js-arrays
? Che cosa stampa?
~~~
const words = ["kiwi", "fig", "banana"];
console.log(words.map(w => w.length).sort((a, b) => b - a).join(","));
~~~
= 6,4,3
> Le lunghezze sono 4, 3, 6; ordinate in modo decrescente e unite con le virgole.
```

```exercise
js-ex-scores
```

> [!SUMMARY]
> - `map` trasforma, `filter` seleziona, `reduce` combina — nessuno modifica l'originale.
> - `find`, `some`, `every`, `includes` cercano negli array.
> - `sort` modifica sul posto e confronta come stringhe, a meno che passi `(a, b) => a - b`.
> - Lo spread `[...a]` copia o unisce; la destrutturazione `[x, y, ...rest]` spacchetta.
