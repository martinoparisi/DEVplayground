---
id: rest-ex-crud
title: CRUD from Python
kind: write
difficulty: intermediate
runtime: python
lesson: rest-errors
skills: rest-errors
---
## Description
Using only the standard library (`urllib.request`, `json`, `os`), write `call(method, path, body=None)` that returns `(status, data)` — also for error statuses (catch `urllib.error.HTTPError`, whose body contains the JSON error; `data` is `None` for 204). Then perform, printing `status` and a short value for each:

1. `POST /todos` with `{"title": "Write docs", "userId": 2}` → print status and new id;
2. `PATCH` that todo with `{"completed": true}` → print status and `completed`;
3. `POST /todos` with `{"title": ""}` → print status and error;
4. `DELETE` the todo → print status;
5. `GET` it again → print status.

## Objective
Send every method and handle both success and error responses.

## Starter
```python
import json
import os
import urllib.request

API = os.environ["PRACTICE_API"]

def call(method, path, body=None):
    with urllib.request.urlopen(API + path) as response:
        return response.status, json.load(response)
```

## Solution
```python
import json
import os
import urllib.error
import urllib.request

API = os.environ["PRACTICE_API"]

def call(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    request = urllib.request.Request(API + path, data=data, method=method, headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request) as response:
            raw = response.read()
            return response.status, json.loads(raw) if raw else None
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read() or b"null")

status, todo = call("POST", "/todos", {"title": "Write docs", "userId": 2})
print(status, todo["id"])
status, updated = call("PATCH", f"/todos/{todo['id']}", {"completed": True})
print(status, updated["completed"])
status, error = call("POST", "/todos", {"title": ""})
print(status, error["error"])
status, _ = call("DELETE", f"/todos/{todo['id']}")
print(status)
status, _ = call("GET", f"/todos/{todo['id']}")
print(status)
```

## Explanation
`urllib` raises `HTTPError` for 4xx/5xx; its `code` and body are still available, so the helper returns them like any other response. The sequence shows the lifecycle of a resource: created (201), modified (200), deleted (204), then gone (404).

## Hints
1. Build a `urllib.request.Request` with `data`, `method` and a JSON content type.
2. Catch `urllib.error.HTTPError` and read `error.code` and `error.read()`.
3. 204 responses have an empty body: return `None`.

## Tests
```test name="Lifecycle"
@@expect
201 16
200 True
422 “title” must be a non-empty string.
204
404
```
