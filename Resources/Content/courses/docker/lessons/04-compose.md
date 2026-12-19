## Several containers, one file

Real applications have several parts: an API, a database, a cache, a worker. **Docker Compose** describes them in one YAML file and starts them together, on a private network where services reach each other by name.

```yaml
# compose.yaml
services:
  api:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql://app:secret@db:5432/app
      REDIS_URL: redis://cache:6379
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
    restart: unless-stopped

  db:
    image: postgres:16-alpine
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: secret
      POSTGRES_DB: app
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "app"]
      interval: 5s
      retries: 10

  cache:
    image: redis:7-alpine

volumes:
  pgdata:
```

Press **Try it** to see the parsed structure. Notes:

- The API connects to `db:5432` — the service name is the hostname on Compose's network. Only `api` publishes a port to the host.
- `depends_on` with `condition: service_healthy` waits for the database's **healthcheck**, not just for the container to start.
- Named volumes (`pgdata`) keep data across `docker compose down`/`up`.
- In real projects, keep passwords in an `.env` file (not committed) and reference them as `${POSTGRES_PASSWORD}`.

## Commands

```bash norun
docker compose up -d            # build (if needed) and start everything
docker compose ps               # status of the services
docker compose logs -f api      # follow one service
docker compose exec db psql -U app
docker compose down             # stop and remove containers (add -v to delete volumes too)
```

```quiz id=dk-compose-q1 type=single skill=dk-compose
? In the file above, which hostname does the API use to reach Redis?
+ `cache`
- `localhost`
- `redis`
- `127.0.0.1:6379`
> Services resolve each other by their service names on the Compose network.
```

```quiz id=dk-compose-q2 type=truefalse skill=dk-compose
? `depends_on` without a condition guarantees the database is ready to accept connections before the API starts.
= false
> It only orders container start-up; use a healthcheck with condition: service_healthy.
```

```exercise
dk-ex-compose
```

> [!SUMMARY]
> - Compose describes multi-container apps: services, ports, environment, volumes, networks.
> - Services reach each other by name; publish only what must be reachable from the host.
> - Healthchecks + `depends_on` conditions sequence start-up; named volumes persist data.
