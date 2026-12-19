---
id: dk-ex-compose
title: A Compose stack
kind: write
difficulty: intermediate
runtime: config
lesson: dk-compose
skills: dk-compose
---
## Description
Write `compose.yaml` with two services:

- `web`: built from the current folder (`build: .`), publishes `"3000:3000"`, environment `DATABASE_URL: postgresql://shop:shop@db:5432/shop`, and depends on `db` with `condition: service_healthy`;
- `db`: image `postgres:16-alpine`, environment `POSTGRES_USER: shop`, `POSTGRES_PASSWORD: shop`, `POSTGRES_DB: shop`, the named volume `dbdata` mounted at `/var/lib/postgresql/data`, and a healthcheck `test: ["CMD", "pg_isready", "-U", "shop"]`.

Declare the `dbdata` volume at the top level.

## Objective
Describe a multi-service app with health-based ordering and persistent storage.

## Starter
```yaml file=compose.yaml
services:
  web:
    build: .
  db:
    image: postgres
```

## Solution
```yaml file=compose.yaml
services:
  web:
    build: .
    ports:
      - "3000:3000"
    environment:
      DATABASE_URL: postgresql://shop:shop@db:5432/shop
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: shop
      POSTGRES_PASSWORD: shop
      POSTGRES_DB: shop
    volumes:
      - dbdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "shop"]
      interval: 5s
      retries: 10

volumes:
  dbdata:
```

## Explanation
The web service reaches the database at host `db`. The healthcheck lets Compose start `web` only once PostgreSQL accepts connections, and the named volume keeps the data when containers are recreated.

## Hints
1. `ports: ["3000:3000"]` and `environment: DATABASE_URL: ...` under `web`.
2. `depends_on: db: condition: service_healthy`.
3. Mount `dbdata:/var/lib/postgresql/data` and declare `volumes: dbdata:` at the root.

## Tests
```test name="Web service"
@@yaml
services.web.build == .
services.web.ports[0] == 3000:3000
services.web.environment.DATABASE_URL ~ @db:5432/
services.web.depends_on.db.condition == service_healthy
```
```test name="Database service"
@@yaml
services.db.image == postgres:16-alpine
services.db.environment.POSTGRES_DB == shop
services.db.volumes[0] == dbdata:/var/lib/postgresql/data
services.db.healthcheck.test count 4
services.db.healthcheck.test[1] == pg_isready
```
```test name="Named volume"
@@yaml
volumes.dbdata exists
```
