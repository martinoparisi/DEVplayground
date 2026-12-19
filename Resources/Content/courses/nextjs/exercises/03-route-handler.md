---
id: next-ex-route-handler
title: A Route Handler
kind: write
difficulty: intermediate
runtime: node
lesson: next-data
skills: next-data
---
## Description
Write the two exports of `app/api/products/route.js` using Web-standard `Request`/`Response`:

- `GET(request)`: returns the products as JSON. Supports `?q=` (case-insensitive name search) and `?max=` (maximum price). An invalid `max` (not a number) returns status 400 with `{"error": "max must be a number"}`.
- `POST(request)`: accepts `{"name": string, "price": number}`; adds the product with the next id and returns it with status 201. Invalid bodies return 400 with `{"error": "invalid product"}`.

## Objective
Read query parameters and JSON bodies, and return correct status codes.

## Starter
```javascript
const products = [
  { id: 1, name: "Keyboard", price: 89 },
  { id: 2, name: "Mouse", price: 25 },
  { id: 3, name: "Monitor", price: 199 },
];

export async function GET(request) {
  return Response.json(products);
}

export async function POST(request) {
  return Response.json({}, { status: 201 });
}
```

## Solution
```javascript
const products = [
  { id: 1, name: "Keyboard", price: 89 },
  { id: 2, name: "Mouse", price: 25 },
  { id: 3, name: "Monitor", price: 199 },
];

export async function GET(request) {
  const { searchParams } = new URL(request.url);
  const q = searchParams.get("q")?.toLowerCase() ?? "";
  const maxParam = searchParams.get("max");
  const max = maxParam === null ? Infinity : Number(maxParam);
  if (Number.isNaN(max)) return Response.json({ error: "max must be a number" }, { status: 400 });
  return Response.json(products.filter(p => p.name.toLowerCase().includes(q) && p.price <= max));
}

export async function POST(request) {
  const body = await request.json().catch(() => null);
  if (!body || typeof body.name !== "string" || !body.name.trim() || typeof body.price !== "number" || body.price < 0) {
    return Response.json({ error: "invalid product" }, { status: 400 });
  }
  const product = { id: Math.max(0, ...products.map(p => p.id)) + 1, name: body.name.trim(), price: body.price };
  products.push(product);
  return Response.json(product, { status: 201 });
}
```

## Explanation
`new URL(request.url).searchParams` reads the query string. `request.json()` rejects on malformed JSON, so `.catch(() => null)` turns that into a validation failure. `Response.json(data, { status })` sets the JSON body, content type and status in one call.

## Hints
1. `const { searchParams } = new URL(request.url);`
2. Convert `max` with `Number` and check `Number.isNaN`.
3. In POST, validate types before adding; return status 201 for created resources.

## Tests
```test name="GET with filters"
@@append
const read = async r => `${r.status} ${JSON.stringify(await r.json())}`;
console.log(await read(await GET(new Request("http://x/api/products?q=MO"))));
console.log(await read(await GET(new Request("http://x/api/products?max=90"))));
console.log(await read(await GET(new Request("http://x/api/products?max=cheap"))));
@@expect
200 [{"id":2,"name":"Mouse","price":25},{"id":3,"name":"Monitor","price":199}]
200 [{"id":1,"name":"Keyboard","price":89},{"id":2,"name":"Mouse","price":25}]
400 {"error":"max must be a number"}
```
```test name="POST validation"
@@append
const read = async r => `${r.status} ${JSON.stringify(await r.json())}`;
const post = body => POST(new Request("http://x/api/products", { method: "POST", body }));
console.log(await read(await post(JSON.stringify({ name: "Webcam", price: 49.9 }))));
console.log(await read(await post(JSON.stringify({ name: "", price: 1 }))));
console.log(await read(await post("{broken")));
@@expect
201 {"id":4,"name":"Webcam","price":49.9}
400 {"error":"invalid product"}
400 {"error":"invalid product"}
```
