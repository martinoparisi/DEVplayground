## Più container, un solo file

Le applicazioni reali hanno più parti: un'API, un database, una cache, un worker. **Docker Compose** le descrive in un unico file YAML e le avvia insieme, su una rete privata in cui i servizi si raggiungono per nome.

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

Premi **Provalo** per vedere la struttura analizzata. Note:

- L'API si collega a `db:5432` — il nome del servizio è il nome host sulla rete di Compose. Solo `api` pubblica una porta sull'host.
- `depends_on` con `condition: service_healthy` aspetta l'**healthcheck** del database, non solo l'avvio del container.
- I volumi con nome (`pgdata`) mantengono i dati tra un `docker compose down` e un `up`.
- Nei progetti reali, tieni le password in un file `.env` (non versionato) e riferiscile come `${POSTGRES_PASSWORD}`.

## Comandi

```bash norun
docker compose up -d            # build (if needed) and start everything
docker compose ps               # status of the services
docker compose logs -f api      # follow one service
docker compose exec db psql -U app
docker compose down             # stop and remove containers (add -v to delete volumes too)
```

```quiz id=dk-compose-q1 type=single skill=dk-compose
? Nel file qui sopra, quale nome host usa l'API per raggiungere Redis?
+ `cache`
- `localhost`
- `redis`
- `127.0.0.1:6379`
> Sulla rete di Compose i servizi si trovano tra loro tramite il nome del servizio.
```

```quiz id=dk-compose-q2 type=truefalse skill=dk-compose
? `depends_on` senza condizione garantisce che il database sia pronto ad accettare connessioni prima che parta l'API.
= false
> Ordina solo l'avvio dei container; usa un healthcheck con condition: service_healthy.
```

```exercise
dk-ex-compose
```

> [!SUMMARY]
> - Compose descrive app con più container: servizi, porte, ambiente, volumi, reti.
> - I servizi si raggiungono per nome; pubblica solo ciò che deve essere raggiungibile dall'host.
> - Healthcheck + condizioni di `depends_on` mettono in sequenza l'avvio; i volumi con nome conservano i dati.
