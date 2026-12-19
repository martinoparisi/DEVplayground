## Resources and URLs

Good REST APIs use **nouns** for URLs and let the **method** say what happens:

| Request | Meaning |
|---------|---------|
| `GET /posts` | list posts |
| `POST /posts` | create a post |
| `GET /posts/7` | read post 7 |
| `PATCH /posts/7` | update some fields of post 7 |
| `DELETE /posts/7` | delete post 7 |
| `GET /posts/7/comments` | comments belonging to post 7 |

Avoid verbs in URLs (`/getPosts`, `/deletePost?id=7`) and keep naming consistent: plural collection names, lower-case, hyphens.

## Query parameters: filter, sort, paginate

Collections can be large, so clients narrow them with **query parameters**. The practice API follows a common convention:

```python
import json
import os
import urllib.request

api = os.environ["PRACTICE_API"]

def get(path):
    with urllib.request.urlopen(api + path) as response:
        return response.status, dict(response.headers), json.load(response)

status, headers, done = get("/todos?completed=true")
print(status, len(done), "completed todos")

_, headers, page = get("/todos?_sort=title&_order=asc&_limit=3&_page=2")
print("page 2:", [t["title"] for t in page], "of", headers["X-Total-Count"], "todos")

_, _, comments = get("/posts/1/comments")
print("post 1 has", len(comments), "comments")

_, _, found = get("/users?q=london")
print("search 'london':", [u["name"] for u in found])
```

- Filtering: `?completed=true&userId=2`.
- Sorting: `?_sort=title&_order=desc`.
- Pagination: `?_limit=10&_page=3`, with the total in a header (`X-Total-Count`) or in an envelope (`{"data": [...], "total": 120}`). Cursor-based pagination (`?after=abc123`) scales better for huge or changing datasets.

## Representations

Responses are JSON documents with consistent field names (`camelCase` or `snake_case`, but one of them), ISO-8601 dates (`2026-11-22T10:15:00Z`), and ids as strings or integers — again, consistently. Related resources are linked by id (`"userId": 2`) or by URL.

```quiz id=rest-design-q1 type=single skill=rest-design
? Which is the most RESTful way to delete order 15?
+ `DELETE /orders/15`
- `POST /deleteOrder?id=15`
- `GET /orders/15/delete`
- `PUT /orders/delete/15`
> The URL identifies the resource; the method expresses the action.
```

```quiz id=rest-design-q2 type=single skill=rest-design
? An endpoint returns 10 items per page and the header `X-Total-Count: 47`. How many pages are there?
+ 5
- 4
- 47
- 10
> ⌈47 / 10⌉ = 5 (the last page has 7 items).
```

```exercise
rest-ex-pagination
```

> [!SUMMARY]
> - URLs name resources (plural nouns); methods express actions; nest for ownership.
> - Query parameters filter, sort and paginate collections.
> - Keep representations consistent: casing, dates, ids, totals.
