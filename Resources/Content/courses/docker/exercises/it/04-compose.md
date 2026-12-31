---
id: dk-ex-compose
title: Uno stack Compose
---
## Description
Scrivi `compose.yaml` con due servizi:

- `web`: costruito dalla cartella corrente (`build: .`), pubblica `"3000:3000"`, ambiente `DATABASE_URL: postgresql://shop:shop@db:5432/shop`, e dipende da `db` con `condition: service_healthy`;
- `db`: immagine `postgres:16-alpine`, ambiente `POSTGRES_USER: shop`, `POSTGRES_PASSWORD: shop`, `POSTGRES_DB: shop`, il volume con nome `dbdata` montato in `/var/lib/postgresql/data`, e un healthcheck `test: ["CMD", "pg_isready", "-U", "shop"]`.

Dichiara il volume `dbdata` al livello principale.

## Objective
Descrivere un'app con più servizi con avvio ordinato in base alla salute e archiviazione persistente.

## Explanation
Il servizio web raggiunge il database all'host `db`. L'healthcheck permette a Compose di avviare `web` solo quando PostgreSQL accetta connessioni, e il volume con nome conserva i dati quando i container vengono ricreati.

## Hints
1. `ports: ["3000:3000"]` e `environment: DATABASE_URL: ...` sotto `web`.
2. `depends_on: db: condition: service_healthy`.
3. Monta `dbdata:/var/lib/postgresql/data` e dichiara `volumes: dbdata:` alla radice.

## Test names
- Servizio web
- Servizio database
- Volume con nome
