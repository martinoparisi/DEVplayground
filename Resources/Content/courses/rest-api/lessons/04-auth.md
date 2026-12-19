## Authentication with tokens

Most APIs authenticate each request with a **token** in the `Authorization` header: `Authorization: Bearer <token>`. The token is obtained by logging in (or created in a dashboard for server-to-server access) and identifies who is calling. The practice API has a protected endpoint that expects the token `letmein`:

```javascript
const api = process.env.PRACTICE_API;

async function getSecret(token) {
  const headers = token ? { Authorization: `Bearer ${token}` } : {};
  const response = await fetch(`${api}/secure`, { headers });
  const body = await response.json();
  return `${response.status} ${response.headers.get("www-authenticate") ?? ""} ${body.secret ?? body.error}`.replace(/\s+/g, " ");
}

console.log(await getSecret());
console.log(await getSecret("wrong"));
console.log(await getSecret("letmein"));
```

- **401 Unauthorized** means "who are you?" — missing or invalid credentials.
- **403 Forbidden** means "I know who you are, and you may not do this".
- Tokens are secrets: send them only over HTTPS, store them server-side (environment variables, secret managers), never in Git or front-end bundles.
- **JWTs** are signed tokens carrying claims (user id, expiry); **OAuth 2** is the standard for delegated access ("Sign in with…", third-party apps).

## CORS

Browsers block JavaScript on one origin (`https://app.example`) from reading responses from another origin (`https://api.example`) unless the API allows it with **CORS** headers such as `Access-Control-Allow-Origin`. CORS protects users in browsers; it is *not* API authentication (servers and scripts ignore it).

## Good practices

- **Version** the API (`/v1/…` or a header) so you can evolve it without breaking clients.
- **Rate limit** clients (429 Too Many Requests with `Retry-After`).
- **Document** it with **OpenAPI**: a machine-readable description that generates docs, clients and tests:

```yaml
openapi: 3.1.0
info:
  title: Todo API
  version: 1.0.0
paths:
  /todos/{id}:
    get:
      summary: Get one todo
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: integer
      responses:
        "200":
          description: The todo
        "404":
          description: Not found
```

```quiz id=rest-auth-q1 type=single skill=rest-auth
? A logged-in user requests another customer's invoice. Correct status?
+ 403 Forbidden
- 401 Unauthorized
- 404 Not Found is never acceptable
- 200 OK
> They are authenticated but not authorised (some APIs return 404 to avoid revealing existence).
```

```quiz id=rest-auth-q2 type=truefalse skill=rest-auth
? Configuring CORS correctly is enough to prevent unauthorised scripts from calling your API.
= false
> CORS is enforced by browsers only; APIs still need authentication and authorisation.
```

```exercise
rest-ex-auth
```

> [!SUMMARY]
> - Send credentials as `Authorization: Bearer …`; 401 = unauthenticated, 403 = not allowed.
> - Keep tokens secret and server-side; CORS governs browsers, not security.
> - Version, rate-limit and document (OpenAPI) your APIs.
