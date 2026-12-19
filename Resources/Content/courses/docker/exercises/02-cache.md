---
id: dk-ex-cache
title: Fix the layer caching
kind: fix
difficulty: intermediate
runtime: config
lesson: dk-dockerfile
skills: dk-dockerfile
---
## Description
This Dockerfile reinstalls every npm dependency whenever any source file changes. Reorder it so that `package.json` and `package-lock.json` are copied and `npm ci` runs **before** the rest of the source is copied. Keep everything else, and use `npm ci` (not `npm install`).

## Objective
Order instructions to maximise layer caching.

## Starter
```dockerfile file=Dockerfile
FROM node:22-alpine
WORKDIR /app
COPY . .
RUN npm install
EXPOSE 3000
CMD ["node", "server.js"]
```

## Solution
```dockerfile file=Dockerfile
FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
EXPOSE 3000
CMD ["node", "server.js"]
```

## Explanation
Layers are cached until an input changes. Copying only the manifest and lock file first means the expensive `npm ci` layer is reused until dependencies change; source edits only invalidate the final `COPY . .`.

## Hints
1. Copy just `package.json package-lock.json ./` first.
2. Then `RUN npm ci` (reproducible installs from the lock file).
3. Only then `COPY . .`.

## Tests
```test name="Manifest copied before install"
@@match
(?ms)^COPY package\.json package-lock\.json \./\s*$.*^RUN npm ci\s*$.*^COPY \. \.\s*$
```
```test name="No npm install"
@@nomatch
npm install
```
```test name="Keeps the rest"
@@match
(?m)^FROM node:22-alpine
(?m)^EXPOSE 3000
(?m)^CMD \["node", ?"server\.js"\]
```
