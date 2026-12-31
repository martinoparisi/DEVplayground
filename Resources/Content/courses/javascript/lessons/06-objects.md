## Object literals

Objects group named values (**properties**):

```javascript
const book = {
  title: "Dune",
  author: "Frank Herbert",
  year: 1965,
  tags: ["sci-fi", "classic"],
};
console.log(book.title, book["year"]);
book.rating = 5;
delete book.year;
console.log(Object.keys(book));
```

Dot notation (`book.title`) is the norm; brackets are needed when the key is in a variable or isn't a valid identifier (`book[key]`, `obj["first-name"]`).

## Shorthand, destructuring and spread

```javascript
const name = "Ada";
const age = 36;
const user = { name, age, role: "admin" };   // shorthand for name: name

const { role, ...personal } = user;           // destructuring with rest
console.log(role, personal);

const updated = { ...user, age: 37 };          // copy with a change
console.log(user.age, updated.age);
```

Spreading creates a **shallow copy**: top-level properties are copied, but nested objects are still shared.

## Iterating over objects

```javascript
const stock = { apples: 3, pears: 0, plums: 12 };
for (const [fruit, count] of Object.entries(stock)) {
  console.log(`${fruit}: ${count}`);
}
const total = Object.values(stock).reduce((a, b) => a + b, 0);
console.log("total", total);
```

## Optional chaining and nullish coalescing

Accessing a property of `undefined` throws. `?.` stops early instead, and `??` provides a fallback only for `null`/`undefined`:

```javascript
const profile = { name: "Ada", address: null, score: 0 };
console.log(profile.address?.city);
console.log(profile.address?.city ?? "unknown city");
console.log(profile.score ?? 10, profile.score || 10);
```

Note the difference in the last line: `||` treats `0` as falsy and replaces it, `??` keeps it.

```quiz id=js-obj-q1 type=predict skill=js-objects
? What does this print?
~~~
const base = { a: 1, b: 2 };
const copy = { ...base, b: 3, c: 4 };
const { a, ...others } = copy;
console.log(a, Object.keys(others).join(""), base.b);
~~~
= 1 bc 2
> The spread copy overrides `b` and adds `c` without touching `base`. Destructuring pulls out `a`, leaving `b` and `c`.
```

## JSON

JSON (JavaScript Object Notation) is the text format of web APIs. It looks like object literals, but keys must be double-quoted and functions are not allowed:

```javascript
const order = { id: 42, items: ["tea", "cake"], paid: false };
const text = JSON.stringify(order);
console.log(text);
const back = JSON.parse(text);
console.log(back.items.length, typeof text, typeof back);
```

## Classes

Classes create many objects with the same shape and behaviour:

```javascript
class Account {
  #balance = 0;              // private field

  constructor(owner) {
    this.owner = owner;
  }

  deposit(amount) {
    if (amount <= 0) throw new Error("amount must be positive");
    this.#balance += amount;
    return this;
  }

  get balance() {
    return this.#balance;
  }
}

const acct = new Account("Ada").deposit(50).deposit(25);
console.log(acct.owner, acct.balance);
```

`this` refers to the object the method was called on. Fields starting with `#` are truly private: code outside the class cannot read them. `get balance()` defines a read-only property.

```quiz id=js-obj-q2 type=single skill=js-objects
? `const s = { score: 0 }`. What is `s.score || 100`?
- `0`
+ `100`
> `||` falls back on any falsy value, including 0. Use `s.score ?? 100` to keep 0.
```

```quiz id=js-obj-q3 type=multiple skill=js-objects
? Which are valid JSON? Select all that apply.
+ `{"name": "Ada", "age": 36}`
- `{name: "Ada"}`
- `{"greet": function () {}}`
+ `[1, 2, {"ok": true}]`
> JSON requires double-quoted keys and only allows strings, numbers, booleans, null, arrays and objects.
```

```exercise
js-ex-inventory
```

> [!SUMMARY]
> - Objects hold named properties; use dots or brackets to access them.
> - Spread copies (shallowly) and merges; destructuring unpacks.
> - `?.` and `??` handle missing values safely.
> - `JSON.stringify`/`JSON.parse` convert to and from text.
> - Classes bundle state and methods; `#fields` are private.
