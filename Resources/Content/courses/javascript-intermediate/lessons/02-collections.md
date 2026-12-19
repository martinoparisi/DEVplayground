## Map: a real dictionary

Plain objects are often used as dictionaries, but their keys are always strings and they inherit properties like `toString`. A `Map` accepts keys of any type, remembers insertion order and knows its size:

```javascript
const visits = new Map();
visits.set("/home", 3);
visits.set("/about", 1);
visits.set("/home", visits.get("/home") + 1);

console.log(visits.get("/home"), visits.has("/contact"), visits.size);
for (const [page, count] of visits) {
  console.log(page, count);
}
console.log([...visits.keys()], Object.fromEntries(visits));
```

Keys can be objects too — handy to attach data to things without modifying them:

```javascript
const ada = { name: "Ada" };
const grace = { name: "Grace" };
const lastLogin = new Map([[ada, "2026-03-01"], [grace, "2026-03-04"]]);
console.log(lastLogin.get(grace));
```

## Grouping

`Map.groupBy` (and `Object.groupBy`) build groups from an array using a key function:

```javascript
const products = [
  { name: "Mug", category: "kitchen", price: 8 },
  { name: "Lamp", category: "home", price: 25 },
  { name: "Pan", category: "kitchen", price: 30 },
];
const byCategory = Object.groupBy(products, p => p.category);
console.log(Object.keys(byCategory), byCategory.kitchen.map(p => p.name));
```

## Set: unique values

A `Set` stores each value once. It is the quickest way to remove duplicates and to test membership:

```javascript
const tags = ["js", "web", "js", "css", "web"];
const unique = new Set(tags);
console.log(unique.size, unique.has("css"), [...unique]);

const a = new Set([1, 2, 3, 4]);
const b = new Set([3, 4, 5]);
console.log([...a].filter(x => b.has(x)), [...new Set([...a, ...b])]);
```

```quiz id=js2-coll-q1 type=predict skill=js2-collections
? What does this print?
~~~
const m = new Map([[1, "one"], ["1", "string one"]]);
console.log(m.size, m.get(1), m.get("1"));
~~~
= 2 one string one
> A Map keeps the number 1 and the string "1" as different keys — a plain object would turn both into the string "1".
```

## The iteration protocol

`for…of`, spread and destructuring work with any **iterable**: an object with a `[Symbol.iterator]` method returning an iterator. The easiest way to write one is a generator method (`*`):

```javascript
class Range {
  constructor(start, end, step = 1) {
    Object.assign(this, { start, end, step });
  }
  *[Symbol.iterator]() {
    for (let n = this.start; n < this.end; n += this.step) yield n;
  }
}

const r = new Range(0, 10, 3);
console.log([...r]);
for (const n of new Range(1, 4)) console.log(n);
const [first, second] = r;
console.log(first + second);
```

Generators are lazy, so an iterable can even be infinite as long as the consumer stops.

```quiz id=js2-coll-q2 type=single skill=js2-collections
? You need to count how often each word appears, keeping the first-seen order. Which is the best fit?
- An array of words
- A `Set`
+ A `Map` from word to count
- A `WeakMap`
> A Map stores word → count, keeps insertion order and has `size`. A Set only records presence.
```

```quiz id=js2-coll-q3 type=truefalse skill=js2-collections
? `[...new Set(array)]` returns the array's values without duplicates, in first-seen order.
= true
> A Set keeps the first occurrence of each value, in insertion order, and spread turns it back into an array.
```

```exercise
js2-ex-inventory
```

> [!SUMMARY]
> - `Map`: any key type, ordered, `size`, `get/set/has/delete`; `Object.fromEntries(map)` converts to an object.
> - `Object.groupBy` / `Map.groupBy` group array items by a key.
> - `Set` removes duplicates and answers `has` quickly.
> - Implement `*[Symbol.iterator]()` to make your objects work with `for…of` and spread.
