## Request, response

Web APIs are built on **HTTP**. A client sends a **request** — a method, a URL, headers and an optional body — and the server answers with a **response** — a status code, headers and an optional body (usually JSON).

```text norun
POST /todos HTTP/1.1
Host: api.example.com
Content-Type: application/json
Authorization: Bearer eyJhbGciOi…

{"title": "Learn HTTP", "userId": 1}

HTTP/1.1 201 Created
Content-Type: application/json
Location: /todos/16

{"id": 16, "title": "Learn HTTP", "userId": 1, "completed": false}
```

**REST** is a style for designing such APIs around **resources** (todos, users) identified by URLs and manipulated with standard methods.

## Methods

| Method | Meaning | Body |
|--------|---------|------|
| `GET` | read a resource or collection | no |
| `POST` | create a resource in a collection | yes |
| `PUT` | replace a resource | yes |
| `PATCH` | modify part of a resource | yes |
| `DELETE` | remove a resource | no |

## Status codes

| Class | Meaning | Common codes |
|-------|---------|--------------|
| 2xx | success | 200 OK, 201 Created, 204 No Content |
| 3xx | redirection | 301, 304 Not Modified |
| 4xx | client error | 400 Bad Request, 401, 403, 404 Not Found, 409 Conflict, 422 Unprocessable |
| 5xx | server error | 500, 502, 503 |

## Talking to the practice API

Dev Playground runs a local practice API (its address is in `PRACTICE_API`; your code may reach only that server). Try the same requests in **Playground › API** too.

```javascript
const api = process.env.PRACTICE_API;

const list = await fetch(`${api}/todos?userId=1`);
console.log("GET /todos?userId=1 →", list.status, list.headers.get("content-type"));
const todos = await list.json();
console.log(todos.length, "todos:", todos.map(t => t.title).join(" | "));

const created = await fetch(`${api}/todos`, {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ title: "Learn HTTP", userId: 1 }),
});
console.log("POST /todos →", created.status, "Location:", created.headers.get("location"));

const missing = await fetch(`${api}/todos/999`);
console.log("GET /todos/999 →", missing.status, (await missing.json()).error);
```

```quiz id=rest-http-q1 type=single skill=rest-http
? A request tries to read `/users/42`, but there is no such user. Which status should the server return?
+ 404 Not Found
- 200 OK with an empty body
- 500 Internal Server Error
- 201 Created
> The resource doesn't exist: a client-side 4xx error.
```

```quiz id=rest-http-q2 type=multiple skill=rest-http
? Which statements are true?
+ 2xx codes mean success
+ A 5xx code means the server failed
- 4xx errors are the server's fault
+ 204 responses have no body
> 4xx means the request itself was wrong (bad data, missing auth, unknown resource).
```

```exercise
rest-ex-client
```

> [!SUMMARY]
> - HTTP request = method + URL + headers + body; response = status + headers + body.
> - REST maps CRUD onto GET/POST/PUT/PATCH/DELETE over resource URLs.
> - Status classes tell success (2xx), client errors (4xx) and server errors (5xx) apart.
