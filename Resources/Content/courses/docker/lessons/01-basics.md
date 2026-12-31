## Why containers

"It works on my machine" happens because programs depend on their environment: the OS libraries, the language version, configuration files. A **container** packages a program *with* its environment and runs it isolated from the host, the same way everywhere — on your Mac, a colleague's Linux laptop, a CI runner or a cloud server.

Containers are not virtual machines: they share the host's kernel and only isolate processes, files and networking, so they start in milliseconds and use little memory. (On macOS, Docker Desktop, OrbStack or Colima run a small Linux VM in which containers live.)

## The vocabulary

| Term | Meaning |
|------|---------|
| **Image** | read-only template: a stack of file-system layers + metadata (default command, env, ports) |
| **Container** | a running instance of an image, with its own writable layer |
| **Registry** | where images are stored and shared (Docker Hub, GitHub Container Registry) |
| **Tag** | a version label: `postgres:16-alpine`, `node:22` |
| **Volume** | persistent storage that outlives containers |

## The everyday commands

```bash norun
docker pull postgres:16-alpine                     # download an image
docker run -d --name db -e POSTGRES_PASSWORD=secret -p 5432:5432 -v pgdata:/var/lib/postgresql/data postgres:16-alpine
docker ps                                          # running containers
docker logs -f db                                  # follow a container's output
docker exec -it db psql -U postgres                # run a command inside it
docker stop db && docker rm db                     # stop and remove (the volume keeps the data)
docker images                                      # local images
docker system df                                   # disk usage
```

- `-d` runs in the background, `--name` gives a stable name.
- `-p 5432:5432` maps a host port to a container port.
- `-v pgdata:/path` mounts a named volume; `-v "$PWD":/app` mounts a host folder (a "bind mount").
- `-e KEY=value` sets environment variables — the standard way to configure containerised apps.

> [!NOTE] Docker in Dev Playground
> Dev Playground itself can use Docker: Go, Rust and PHP code runs in hardened containers when those toolchains aren't installed, and the PostgreSQL/MySQL courses run real servers in containers. Those containers have **no network**, dropped capabilities and memory/CPU limits — the same flags you'll meet in lesson 3.

The commands above need Docker on your machine and the internet to pull images, so run them in your own terminal. In this course, the Dockerfiles and Compose files you write are checked by Dev Playground's built-in checker.

```quiz id=dk-basics-q1 type=single skill=dk-basics
? What happens to files written inside a container (not in a volume) when the container is removed?
+ They are deleted together with the container's writable layer
- They are saved into the image
- They move to the host's home folder
- They are pushed to the registry
> Persistent data belongs in volumes or bind mounts.
```

```quiz id=dk-basics-q2 type=single skill=dk-basics
? `docker run -p 8080:3000 my-api` — which port do you open in the browser?
+ http://localhost:8080
- http://localhost:3000
- Both work
- Neither: -p only exposes UDP
> The format is host:container; the app listens on 3000 inside, reachable on 8080 outside.
```

```exercise
dk-ex-first-dockerfile
```

> [!SUMMARY]
> - Images are layered templates; containers are running instances; registries share images.
> - `run`, `ps`, `logs`, `exec`, `stop`, `rm` manage containers; `-p`, `-v`, `-e` configure them.
> - Keep persistent data in volumes.
