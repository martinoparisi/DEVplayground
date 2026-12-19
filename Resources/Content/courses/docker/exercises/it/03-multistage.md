---
id: dk-ex-multistage
title: Immagine Go multi-stage
---
## Description
Scrivi un Dockerfile a due fasi per un'API in Go:

- fase `build` da `golang:1-alpine`: `WORKDIR /src`, copia `go.mod` e `go.sum`, `RUN go mod download`, copia il resto, compila con `CGO_ENABLED=0 go build -o /out/api .`;
- fase finale da `gcr.io/distroless/static-debian12`: copia `/out/api` dalla fase di build in `/api`, passa all'utente `nonroot` e imposta `ENTRYPOINT ["/api"]`.

## Objective
Separare build ed esecuzione ed eseguire come non root.

## Explanation
La fase di build ha la toolchain di Go; l'immagine finale contiene solo il binario statico su una base distroless minima, eseguito da un utente senza privilegi.

## Hints
1. Dai un nome alla prima fase: `FROM golang:1-alpine AS build`.
2. Usa `COPY --from=build /out/api /api` nella seconda fase.
3. Aggiungi `USER nonroot` prima dell'`ENTRYPOINT`.

## Test names
- Due fasi
- Dipendenze in cache, build statica
- Fase di esecuzione minima
