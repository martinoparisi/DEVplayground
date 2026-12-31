---
id: js2-ex-order
title: Validating an order
kind: write
difficulty: intermediate
runtime: node
lesson: js2-errors
skills: js2-errors
---
## Description
Write `class ValidationError extends Error` with a `field` property, `name` `"ValidationError"` and message `"<field>: <reason>"`, and `parseOrder(text)`, which parses JSON text and returns `{ customer, items, total }` (`total` = sum of `price × qty`, rounded to 2 decimals). It throws a `ValidationError`:

- `body: invalid JSON` when the text can't be parsed — with the original `SyntaxError` as its `cause`;
- `customer: is required` when `customer` is missing or an empty string;
- `items: must not be empty` when `items` is not a non-empty array;
- `items[i].qty: must be a positive integer` for the first item with a bad quantity.

## Objective
Model failures with an Error subclass and keep the original cause.

## Checks
- require `cause` Pass the original error as `cause`.

## Starter
```javascript
class ValidationError extends Error {}

function parseOrder(text) {
  return JSON.parse(text);
}
```

## Solution
```javascript
class ValidationError extends Error {
  constructor(field, reason, options) {
    super(`${field}: ${reason}`, options);
    this.name = "ValidationError";
    this.field = field;
  }
}

function parseOrder(text) {
  let data;
  try {
    data = JSON.parse(text);
  } catch (err) {
    throw new ValidationError("body", "invalid JSON", { cause: err });
  }
  const { customer, items } = data ?? {};
  if (typeof customer !== "string" || customer === "") throw new ValidationError("customer", "is required");
  if (!Array.isArray(items) || items.length === 0) throw new ValidationError("items", "must not be empty");
  items.forEach((item, i) => {
    if (!Number.isInteger(item.qty) || item.qty <= 0) {
      throw new ValidationError(`items[${i}].qty`, "must be a positive integer");
    }
  });
  const total = Math.round(items.reduce((sum, item) => sum + item.price * item.qty, 0) * 100) / 100;
  return { customer, items, total };
}
```

## Explanation
Each failure becomes a `ValidationError` whose `field` says exactly what is wrong, so a form could highlight it. The JSON failure keeps the parser's `SyntaxError` as `cause`, which is passed through to `Error`'s constructor. Rounding with `Math.round(x * 100) / 100` keeps the total a number.

## Hints
1. The constructor calls `super(`${field}: ${reason}`, options)` so `{ cause }` reaches `Error`.
2. Wrap only `JSON.parse` in `try/catch`; validate afterwards, in order.
3. `Number.isInteger(item.qty) && item.qty > 0`; round with `Math.round(total * 100) / 100`.

## Tests
```test name="Valid order"
@@append
console.log(parseOrder('{"customer": "Ada", "items": [{"name": "tea", "price": 2.35, "qty": 3}, {"name": "cake", "price": 4.1, "qty": 1}]}').total);
@@expect
11.15
```
```test name="Each validation error"
@@append
const bad = ['{oops', '{"items": []}', '{"customer": "Bob", "items": []}', '{"customer": "Bob", "items": [{"price": 1, "qty": 2}, {"price": 1, "qty": 1.5}]}', "null"];
for (const text of bad) {
  try {
    parseOrder(text);
  } catch (err) {
    console.log(err instanceof ValidationError, err.name, err.field, "|", err.message, "|", err.cause?.name ?? "-");
  }
}
@@expect
true ValidationError body | body: invalid JSON | SyntaxError
true ValidationError customer | customer: is required | -
true ValidationError items | items: must not be empty | -
true ValidationError items[1].qty | items[1].qty: must be a positive integer | -
true ValidationError customer | customer: is required | -
```
