## Multi-stage builds

Compilers, dev dependencies and build caches are needed to *build* an app, not to *run* it. A **multi-stage** Dockerfile builds in one stage and copies only the result into a small final stage:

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

For compiled languages the gain is dramatic: a Go binary built in `golang:1` (~800 MB) can run from `gcr.io/distroless/static` or even `scratch` (a few MB).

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

## Security checklist

- **Don't run as root**: add `USER` (many official images ship a user such as `node`; otherwise create one).
- **Pin base images** to a specific version (`python:3.13-slim`, ideally by digest), and rebuild regularly for security patches.
- **Small bases** (`-slim`, `alpine`, distroless) mean fewer packages and fewer vulnerabilities.
- **No secrets in images**: never `COPY .env` or put tokens in `ENV`/`ARG` — every layer can be inspected. Pass secrets at runtime (environment, secret mounts).
- **Limit containers at runtime**: `--read-only`, `--cap-drop ALL`, `--security-opt no-new-privileges`, `--memory`, `--cpus`, `--pids-limit`, and `--network none` when no network is needed.
- Scan images (`docker scout`, Trivy) in CI.

```quiz id=dk-prod-q1 type=single skill=dk-production
? Why does the final stage use `COPY --from=build`?
+ To take only the built artifacts from the build stage, leaving compilers and dev dependencies behind
- To copy files from the host's build folder
- To pull an image called "build" from Docker Hub
- To make the build faster by skipping caching
> Each stage is separate; --from copies files out of an earlier stage.
```

```quiz id=dk-prod-q2 type=multiple skill=dk-production
? Which practices reduce a container's risk?
+ Running as a non-root user
+ Using a slim or distroless base image
+ Passing secrets at runtime instead of baking them into the image
- `COPY . .` including the `.env` file
> Anything copied into an image layer can be extracted by whoever has the image.
```

```exercise
dk-ex-multistage
```

> [!SUMMARY]
> - Multi-stage builds keep build tools out of the final image.
> - Run as non-root, pin small base images, never bake secrets into layers.
> - Restrict containers at runtime (read-only, dropped capabilities, resource limits).
