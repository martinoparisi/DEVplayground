## Build multi-stage

Compilatori, dipendenze di sviluppo e cache di build servono per *costruire* un'app, non per *eseguirla*. Un Dockerfile **multi-stage** costruisce in una fase e copia solo il risultato in una fase finale piccola:

```dockerfile
# Stage 1: build
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2: run
FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --from=build /app/dist ./dist
USER node
EXPOSE 3000
CMD ["node", "dist/server.js"]
```

Per i linguaggi compilati il guadagno è enorme: un binario Go costruito in `golang:1` (~800 MB) può girare da `gcr.io/distroless/static` o perfino da `scratch` (pochi MB).

```dockerfile
FROM golang:1-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/api ./cmd/api

FROM gcr.io/distroless/static-debian12
COPY --from=build /out/api /api
USER nonroot
ENTRYPOINT ["/api"]
```

## Lista di controllo per la sicurezza

- **Non eseguire come root**: aggiungi `USER` (molte immagini ufficiali includono un utente come `node`; altrimenti creane uno).
- **Fissa le immagini di base** a una versione specifica (`python:3.13-slim`, idealmente tramite digest), e ricostruisci regolarmente per le patch di sicurezza.
- **Basi piccole** (`-slim`, `alpine`, distroless) significano meno pacchetti e meno vulnerabilità.
- **Niente segreti nelle immagini**: mai `COPY .env` né token in `ENV`/`ARG` — ogni strato può essere ispezionato. Passa i segreti a runtime (ambiente, mount dei segreti).
- **Limita i container a runtime**: `--read-only`, `--cap-drop ALL`, `--security-opt no-new-privileges`, `--memory`, `--cpus`, `--pids-limit` e `--network none` quando la rete non serve.
- Analizza le immagini (`docker scout`, Trivy) nella CI.

```quiz id=dk-prod-q1 type=single skill=dk-production
? Perché la fase finale usa `COPY --from=build`?
+ Per prendere dalla fase di build solo gli artefatti prodotti, lasciando indietro compilatori e dipendenze di sviluppo
- Per copiare file dalla cartella di build dell'host
- Per scaricare da Docker Hub un'immagine chiamata «build»
- Per rendere la build più veloce saltando la cache
> Ogni fase è separata; --from copia file da una fase precedente.
```

```quiz id=dk-prod-q2 type=multiple skill=dk-production
? Quali pratiche riducono il rischio di un container?
+ Eseguire come utente non root
+ Usare un'immagine di base slim o distroless
+ Passare i segreti a runtime invece di incorporarli nell'immagine
- `COPY . .` compreso il file `.env`
> Tutto ciò che viene copiato in uno strato dell'immagine può essere estratto da chi possiede l'immagine.
```

```exercise
dk-ex-multistage
```

> [!SUMMARY]
> - Le build multi-stage tengono gli strumenti di build fuori dall'immagine finale.
> - Esegui come non root, fissa immagini di base piccole, non incorporare mai segreti negli strati.
> - Limita i container a runtime (sola lettura, capability ridotte, limiti di risorse).
