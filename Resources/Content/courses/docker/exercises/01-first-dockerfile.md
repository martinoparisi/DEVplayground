---
id: dk-ex-first-dockerfile
title: A first Dockerfile
kind: write
difficulty: beginner
runtime: config
lesson: dk-basics
skills: dk-basics, dk-dockerfile
---
## Description
Write a Dockerfile for a small Python script `app.py`:

- base image `python:3.13-slim`;
- working directory `/app`;
- copy `app.py` into it;
- run it by default with `CMD ["python", "app.py"]` (exec form).

## Objective
Use FROM, WORKDIR, COPY and CMD.

## Starter
```dockerfile file=Dockerfile
FROM python
```

## Solution
```dockerfile file=Dockerfile
FROM python:3.13-slim
WORKDIR /app
COPY app.py .
CMD ["python", "app.py"]
```

## Explanation
A pinned slim base image, a working directory, the file, and a default command in exec form (no shell in between, so signals reach Python directly).

## Hints
1. `FROM python:3.13-slim` — always pin a version.
2. `WORKDIR /app` then `COPY app.py .`.
3. `CMD ["python", "app.py"]` uses JSON array syntax.

## Tests
```test name="Pinned slim base image"
@@match
(?m)^FROM python:3\.13-slim\s*$
```
```test name="Working directory and copy"
@@match
(?m)^WORKDIR /app\s*$
(?m)^COPY app\.py (\.|/app/?|\./)\s*$
```
```test name="Exec-form command"
@@match
(?m)^CMD \["python", ?"app\.py"\]\s*$
```
