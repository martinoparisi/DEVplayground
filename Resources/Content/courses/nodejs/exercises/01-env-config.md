---
id: node-ex-env-config
title: Parse a .env file
kind: write
difficulty: beginner
runtime: node
lesson: node-modules
skills: node-modules
---
## Description
Standard input contains a `.env`-style file. Parse it into an object and print it as JSON with keys sorted alphabetically (`JSON.stringify(result)` of an object built in sorted order):

- `KEY=value` lines; spaces around the key and value are trimmed;
- blank lines and lines starting with `#` are ignored;
- values wrapped in double quotes lose the quotes;
- `true`/`false` become booleans, and values made only of digits become numbers.

## Objective
Read stdin in Node, process lines and produce JSON.

## Starter
```javascript
import { readFileSync } from "node:fs";

const input = readFileSync(0, "utf8");
console.log(JSON.stringify({}));
```

## Solution
```javascript
import { readFileSync } from "node:fs";

const input = readFileSync(0, "utf8");
const result = {};
for (const raw of input.split("\n")) {
  const line = raw.trim();
  if (!line || line.startsWith("#") || !line.includes("=")) continue;
  const index = line.indexOf("=");
  const key = line.slice(0, index).trim();
  let value = line.slice(index + 1).trim();
  if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) value = value.slice(1, -1);
  else if (value === "true" || value === "false") value = value === "true";
  else if (/^\d+$/.test(value)) value = Number(value);
  result[key] = value;
}
const sorted = Object.fromEntries(Object.entries(result).sort(([a], [b]) => a.localeCompare(b)));
console.log(JSON.stringify(sorted));
```

## Explanation
`readFileSync(0)` reads file descriptor 0, standard input. Splitting at the **first** `=` keeps values that contain `=` intact. Quoted values stay strings even if they look like numbers.

## Hints
1. Read stdin with `readFileSync(0, "utf8")` and split on `"\n"`.
2. Use `line.indexOf("=")` and `slice` so values may contain `=`.
3. Build a sorted object with `Object.fromEntries(Object.entries(obj).sort(...))`.

## Tests
```test name="Typical file"
@@stdin
# server settings
PORT=3000
HOST = localhost
DEBUG=true

SECRET="a=b c"
ZIP="00123"
@@expect
{"DEBUG":true,"HOST":"localhost","PORT":3000,"SECRET":"a=b c","ZIP":"00123"}
```
```test name="Empty input" hidden
@@stdin

@@expect
{}
```
