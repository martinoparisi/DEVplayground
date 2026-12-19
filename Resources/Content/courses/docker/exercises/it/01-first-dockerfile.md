---
id: dk-ex-first-dockerfile
title: Un primo Dockerfile
---
## Description
Scrivi un Dockerfile per un piccolo script Python `app.py`:

- immagine di base `python:3.13-slim`;
- directory di lavoro `/app`;
- copia `app.py` al suo interno;
- eseguilo per default con `CMD ["python", "app.py"]` (forma exec).

## Objective
Usare FROM, WORKDIR, COPY e CMD.

## Explanation
Un'immagine di base slim con versione fissata, una directory di lavoro, il file e un comando predefinito in forma exec (nessuna shell in mezzo, così i segnali arrivano direttamente a Python).

## Hints
1. `FROM python:3.13-slim` — fissa sempre una versione.
2. `WORKDIR /app` poi `COPY app.py .`.
3. `CMD ["python", "app.py"]` usa la sintassi degli array JSON.

## Test names
- Immagine di base slim con versione fissata
- Directory di lavoro e copia
- Comando in forma exec
