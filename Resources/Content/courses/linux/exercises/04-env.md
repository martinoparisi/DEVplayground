---
id: lx-ex-env
title: Configuration from the environment
kind: write
difficulty: intermediate
runtime: bash
lesson: lx-ops
skills: lx-ops
---
## Description
Write a function `show_config` that prints the effective configuration of a service:

- `PORT` defaults to `8080`, `APP_ENV` to `development`, `LOG_LEVEL` to `info` (use them if set and not empty);
- in `production`, a missing `DATABASE_URL` prints `error: DATABASE_URL is required` to **stderr** and returns `1`;
- otherwise print `port=… env=… log=… db=…` where `db` is `set` or `unset` (never print the URL itself).

## Objective
Read environment variables with defaults and validate them.

## Starter
```bash
show_config() {
    echo "port=$PORT env=$APP_ENV log=$LOG_LEVEL db=$DATABASE_URL"
}
```

## Solution
```bash
show_config() {
    local port="${PORT:-8080}" env="${APP_ENV:-development}" log="${LOG_LEVEL:-info}"
    if [ "$env" = "production" ] && [ -z "${DATABASE_URL:-}" ]; then
        echo "error: DATABASE_URL is required" >&2
        return 1
    fi
    echo "port=$port env=$env log=$log db=$([ -n "${DATABASE_URL:-}" ] && echo set || echo unset)"
}
```

## Explanation
`${VAR:-default}` substitutes the default when the variable is unset **or empty**. Secrets such as connection strings should never be printed in logs, so the function only reports whether one is present.

## Hints
1. `local port="${PORT:-8080}"` and similar for the others.
2. In production, check `[ -z "${DATABASE_URL:-}" ]` and write the error with `>&2`.
3. Print `set`/`unset` instead of the URL.

## Tests
```test name="Defaults and overrides"
@@append
show_config
PORT=3000 LOG_LEVEL=debug show_config
APP_ENV=staging DATABASE_URL=postgres://secret show_config
@@expect
port=8080 env=development log=info db=unset
port=3000 env=development log=debug db=unset
port=8080 env=staging log=info db=set
```
```test name="Production requires a database"
@@append
APP_ENV=production show_config 2>&1; echo "status $?"
APP_ENV=production DATABASE_URL=x PORT= show_config
@@expect
error: DATABASE_URL is required
status 1
port=8080 env=production log=info db=set
```
