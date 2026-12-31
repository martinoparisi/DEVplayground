---
id: dk-ex-multistage
title: Multi-stage Go image
kind: write
difficulty: intermediate
runtime: config
lesson: dk-production
skills: dk-production
---
## Description
Write a two-stage Dockerfile for a Go API:

- stage `build` from `golang:1-alpine`: `WORKDIR /src`, copy `go.mod` and `go.sum`, `RUN go mod download`, copy the rest, build with `CGO_ENABLED=0 go build -o /out/api .`;
- final stage from `gcr.io/distroless/static-debian12`: copy `/out/api` from the build stage to `/api`, switch to user `nonroot`, and set `ENTRYPOINT ["/api"]`.

## Objective
Separate build and runtime and run as non-root.

## Starter
```dockerfile file=Dockerfile
FROM golang:1-alpine
WORKDIR /src
COPY . .
RUN go build -o /out/api .
ENTRYPOINT ["/out/api"]
```

## Solution
```dockerfile file=Dockerfile
FROM golang:1-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /out/api .

FROM gcr.io/distroless/static-debian12
COPY --from=build /out/api /api
USER nonroot
ENTRYPOINT ["/api"]
```

## Explanation
The build stage has the Go toolchain; the final image only contains the static binary on a minimal distroless base, running as an unprivileged user.

## Hints
1. Name the first stage: `FROM golang:1-alpine AS build`.
2. Use `COPY --from=build /out/api /api` in the second stage.
3. Add `USER nonroot` before the `ENTRYPOINT`.

## Tests
```test name="Two stages"
@@match
(?m)^FROM golang:1-alpine AS build\s*$
(?m)^FROM gcr\.io/distroless/static-debian12\s*$
```
```test name="Dependencies cached, static build"
@@match
(?ms)^COPY go\.mod go\.sum \./\s*$.*^RUN go mod download\s*$
(?m)^RUN CGO_ENABLED=0 go build -o /out/api \.\s*$
```
```test name="Minimal runtime stage"
@@match
(?m)^COPY --from=build /out/api /api\s*$
(?ms)^USER nonroot\s*$.*^ENTRYPOINT \["/api"\]\s*$
```
