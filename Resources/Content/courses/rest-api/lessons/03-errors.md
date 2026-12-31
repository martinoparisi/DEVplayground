## Errors are part of the API

Clients need to know **what** went wrong and **whose** fault it is. Use the right status code and a consistent JSON error body:

```json norun
{ "error": "“title” must be a non-empty string.", "field": "title" }
```

- `400 Bad Request`: malformed request (invalid JSON, wrong content type).
- `422 Unprocessable Content`: well-formed but invalid data (missing field, wrong type).
- `404 Not Found`, `405 Method Not Allowed`, `409 Conflict` (e.g. duplicate email).
- `5xx`: the server failed — clients may retry later.

```javascript
const api = process.env.PRACTICE_API;

async function request(method, path, body) {
  const response = await fetch(api + path, {
    method,
    headers: body ? { "Content-Type": "application/json" } : {},
    body: body === undefined ? undefined : typeof body === "string" ? body : JSON.stringify(body),
  });
  const data = response.status === 204 ? null : await response.json();
  if (!response.ok) return `${response.status} ✗ ${data.error}`;
  return `${response.status} ✓ ${JSON.stringify(data).slice(0, 60)}`;
}

console.log(await request("POST", "/todos", { title: "", userId: 1 }));
console.log(await request("POST", "/todos", "{not json"));
console.log(await request("POST", "/todos", { title: "Valid", userId: 1, priority: "high" }));
console.log(await request("DELETE", "/todos"));
console.log(await request("GET", "/todos/abc"));
```

## PUT vs PATCH

- `PUT /todos/3` with `{"title": "New", "userId": 1}` **replaces** the resource: fields you omit are reset to defaults.
- `PATCH /todos/3` with `{"completed": true}` changes **only** the fields sent.

```python
import json
import os
import urllib.request

api = os.environ["PRACTICE_API"]

def send(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(api + path, data=data, method=method, headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req) as response:
        return json.load(response)

print(send("PATCH", "/todos/4", {"completed": True}))
print(send("PUT", "/todos/4", {"title": "Replaced", "userId": 3}))
```

## Idempotency and retries

An operation is **idempotent** if doing it twice has the same effect as doing it once. GET, PUT and DELETE are idempotent; POST is not (two POSTs create two resources). That's why clients can safely retry a timed-out PUT, but retrying a POST may create duplicates — APIs such as payment providers accept an `Idempotency-Key` header to make POST retries safe.

Retry only on errors that may be temporary (network failures, 429, 502/503/504), with exponential backoff, and never on 4xx validation errors.

```quiz id=rest-err-q1 type=single skill=rest-errors
? A client sends `{"price": "free"}` where a number is required. Best response?
+ 422 with a JSON error naming the field
- 500 Internal Server Error
- 200 with the item saved anyway
- 404 Not Found
> The request is well-formed JSON but semantically invalid.
```

```quiz id=rest-err-q2 type=multiple skill=rest-errors
? Which requests are safe to retry automatically after a timeout?
+ `GET /orders/9`
+ `PUT /orders/9` with the full order
+ `DELETE /orders/9`
- `POST /orders` without an idempotency key
> Idempotent methods produce the same end state no matter how many times they run.
```

```exercise
rest-ex-crud
```

> [!SUMMARY]
> - Choose precise status codes and return consistent JSON error bodies.
> - PUT replaces, PATCH modifies; validate both.
> - GET/PUT/DELETE are idempotent and retryable; protect POST retries with idempotency keys.
