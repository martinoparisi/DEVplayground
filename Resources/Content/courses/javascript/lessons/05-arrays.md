## Arrays

An array is an ordered list of values, indexed from 0:

```javascript
const langs = ["Python", "JavaScript", "SQL"];
console.log(langs[0], langs.length, langs.at(-1));
langs.push("Git");
console.log(langs.includes("SQL"), langs.indexOf("Git"));
for (const lang of langs) console.log("-", lang);
```

`for...of` iterates the **values**. (Its cousin `for...in` iterates keys/indexes as strings — avoid it for arrays.)

## map, filter, reduce

These three methods replace most hand-written loops. None of them modifies the original array.

```javascript
const prices = [12, 5, 30, 8];

const withVat = prices.map((p) => p * 1.22);
const cheap = prices.filter((p) => p < 10);
const total = prices.reduce((sum, p) => sum + p, 0);

console.log(withVat.map((p) => p.toFixed(2)));
console.log(cheap, total);
```

- `map(fn)` → a new array of the same length, each item transformed.
- `filter(fn)` → a new array with the items for which `fn` returns truthy.
- `reduce(fn, initial)` → a single value; `fn(accumulator, item)` returns the next accumulator. Always pass an initial value.

They chain naturally:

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
? What does this print?
~~~
const nums = [1, 2, 3, 4, 5];
const result = nums.filter(n => n % 2 === 1).map(n => n * 10).reduce((a, b) => a + b, 0);
console.log(result);
~~~
= 90
> Odd numbers 1, 3, 5 → 10, 30, 50 → sum 90.
```

## Searching

```javascript
const users = [
  { id: 1, name: "Ada", admin: true },
  { id: 2, name: "Bob", admin: false },
];
console.log(users.find((u) => u.id === 2).name);
console.log(users.some((u) => u.admin), users.every((u) => u.admin));
console.log(users.findIndex((u) => u.name === "Zed"));
```

`find` returns the first match or `undefined`; `some`/`every` answer yes/no questions.

## Sorting needs a compare function

`sort` modifies the array in place and, by default, compares items **as strings**:

```javascript
const values = [10, 9, 100, 1];
console.log([...values].sort());
console.log([...values].sort((a, b) => a - b));
```

The compare function returns a negative number if `a` should come first, positive if `b` should. `[...values]` copies the array first so the original is untouched.

> [!MISTAKE] Sorting numbers without a compare function
> `[10, 9, 100, 1].sort()` gives `[1, 10, 100, 9]` because "100" < "9" as text. Always pass `(a, b) => a - b` for numbers.

## Spread and destructuring

```javascript
const first = [1, 2];
const second = [3, 4];
const all = [...first, ...second, 5];
const [head, next, ...rest] = all;
console.log(all, head, next, rest);
```

```quiz id=js-arr-q2 type=single skill=js-arrays
? Which method should you use to get the first user named "Ada"?
- `filter`
+ `find`
- `map`
- `reduce`
> `find` stops at the first match and returns that element; `filter` returns an array of all matches.
```

```quiz id=js-arr-q3 type=predict skill=js-arrays
? What does this print?
~~~
const words = ["kiwi", "fig", "banana"];
console.log(words.map(w => w.length).sort((a, b) => b - a).join(","));
~~~
= 6,4,3
> Lengths are 4, 3, 6; sorted descending and joined with commas.
```

```exercise
js-ex-scores
```

> [!SUMMARY]
> - `map` transforms, `filter` selects, `reduce` combines — none mutates the original.
> - `find`, `some`, `every`, `includes` search arrays.
> - `sort` mutates and compares as strings unless you pass `(a, b) => a - b`.
> - Spread `[...a]` copies or merges; destructuring `[x, y, ...rest]` unpacks.
