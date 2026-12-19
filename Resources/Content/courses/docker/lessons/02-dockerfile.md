## A recipe for an image

A **Dockerfile** lists instructions; each one creates a layer:

```dockerfile
# syntax=docker/dockerfile:1
FROM python:3.13-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

Press **Try it** to see how the checker reads it (instructions, in order).

| Instruction | Purpose |
|-------------|---------|
| `FROM` | base image (always first) |
| `WORKDIR` | working directory for the following instructions (created if needed) |
| `COPY src dest` | copy files from the build context |
| `RUN cmd` | execute a command at build time (install packages) |
| `ENV KEY=value` | environment variables |
| `EXPOSE` | documents the port the app listens on |
| `CMD [...]` | default command when the container starts (exec form, JSON array) |
| `ENTRYPOINT [...]` | fixed executable; `CMD` then supplies default arguments |

## Layer caching

Docker reuses a cached layer if the instruction and its inputs haven't changed — and invalidates every layer **after** the first change. Order instructions from least to most frequently changing:

1. base image and system packages;
2. dependency manifest (`requirements.txt`, `package.json` + lock file) and the install step;
3. your source code (changes all the time).

With that order, editing a `.py` file rebuilds only the last `COPY`, not the slow dependency install.

## .dockerignore

The **build context** (the folder you build from) is sent to Docker. A `.dockerignore` file keeps junk and secrets out of it — and out of the image:

```text norun
.git
node_modules
__pycache__
*.log
.env
dist
```

## Building and running

```bash norun
docker build -t my-api:1.0 .
docker run --rm -p 8000:8000 my-api:1.0
```

```quiz id=dk-df-q1 type=single skill=dk-dockerfile
? Which order keeps dependency installs cached when only source code changes?
+ COPY package.json package-lock.json → RUN npm ci → COPY . .
- COPY . . → RUN npm ci
- RUN npm ci → COPY package.json
- COPY . . → COPY package.json → RUN npm ci
> Copy the manifest first, install, then copy the frequently changing source.
```

```quiz id=dk-df-q2 type=single skill=dk-dockerfile
? What's the difference between RUN and CMD?
+ RUN executes at build time; CMD is the default command when a container starts
- RUN starts the container; CMD builds the image
- They are synonyms
- CMD can only be used once per build stage, RUN never
> RUN changes the image; CMD configures how it runs.
```

```exercise
dk-ex-cache
```

> [!SUMMARY]
> - `FROM`, `WORKDIR`, `COPY`, `RUN`, `ENV`, `EXPOSE`, `CMD` build an image layer by layer.
> - Order instructions for caching: dependencies before source code.
> - `.dockerignore` keeps the build context small and secrets out of images.
