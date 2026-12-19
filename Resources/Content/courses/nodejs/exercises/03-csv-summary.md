---
id: node-ex-csv-summary
title: Stream a CSV file
kind: write
difficulty: intermediate
runtime: node
lesson: node-fs
skills: node-fs
---
## Description
Write `async function summarize(filePath)` that reads a CSV file **line by line** (with `readline` over a read stream). The first line is a header `product,quantity,price`. Return an object:

```js
{ rows: 3, revenue: 41.5, best: "mug" }
```

- `revenue` is the sum of `quantity * price`, rounded to 2 decimals;
- `best` is the product with the highest revenue;
- skip blank lines.

The tests write a file and call your function.

## Objective
Use `fs.createReadStream`, `readline` and `for await`.

## Starter
```javascript
import { readFile } from "node:fs/promises";

async function summarize(filePath) {
  const text = await readFile(filePath, "utf8");
  return { rows: text.split("\n").length, revenue: 0, best: null };
}
```

## Solution
```javascript
import { createReadStream } from "node:fs";
import readline from "node:readline";

async function summarize(filePath) {
  const reader = readline.createInterface({ input: createReadStream(filePath), crlfDelay: Infinity });
  let rows = 0, revenue = 0, header = true;
  const perProduct = new Map();
  for await (const line of reader) {
    if (header) { header = false; continue; }
    if (!line.trim()) continue;
    const [product, quantity, price] = line.split(",");
    const amount = Number(quantity) * Number(price);
    rows++;
    revenue += amount;
    perProduct.set(product, (perProduct.get(product) ?? 0) + amount);
  }
  let best = null;
  for (const [product, amount] of perProduct) if (best === null || amount > perProduct.get(best)) best = product;
  return { rows, revenue: Math.round(revenue * 100) / 100, best };
}
```

## Explanation
`readline` yields lines as the file streams in, so memory stays constant. A `Map` accumulates revenue per product, and the best one is found in a final pass.

## Hints
1. `readline.createInterface({ input: createReadStream(filePath), crlfDelay: Infinity })`.
2. `for await (const line of reader)` — skip the header and blank lines.
3. Keep a `Map` of product → revenue; round with `Math.round(x * 100) / 100`.

## Tests
```test name="Small file"
@@append
import { writeFile } from "node:fs/promises";
await writeFile("sales.csv", "product,quantity,price\nmug,3,8.5\npen,10,1.2\n\nmug,1,4\n");
console.log(JSON.stringify(await summarize("sales.csv")));
@@expect
{"rows":3,"revenue":41.5,"best":"mug"}
```
```test name="Large file" hidden
@@append
import { writeFile } from "node:fs/promises";
const lines = ["product,quantity,price"];
for (let i = 0; i < 20000; i++) lines.push(`${i % 2 ? "a" : "b"},1,${i % 2 ? 2 : 1}`);
await writeFile("big.csv", lines.join("\n"));
console.log(JSON.stringify(await summarize("big.csv")));
@@expect
{"rows":20000,"revenue":30000,"best":"a"}
```
