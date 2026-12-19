## Una ricetta per un'immagine

Un **Dockerfile** elenca delle istruzioni; ognuna crea uno strato:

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

Premi **Provalo** per vedere come lo legge il verificatore (le istruzioni, in ordine).

| Istruzione | Scopo |
|-------------|---------|
| `FROM` | immagine di base (sempre per prima) |
| `WORKDIR` | directory di lavoro per le istruzioni successive (creata se serve) |
| `COPY src dest` | copia file dal contesto di build |
| `RUN cmd` | esegue un comando in fase di build (installa pacchetti) |
| `ENV KEY=value` | variabili d'ambiente |
| `EXPOSE` | documenta la porta su cui ascolta l'app |
| `CMD [...]` | comando predefinito all'avvio del container (forma exec, array JSON) |
| `ENTRYPOINT [...]` | eseguibile fisso; `CMD` fornisce poi gli argomenti predefiniti |

## La cache degli strati

Docker riusa uno strato in cache se l'istruzione e i suoi input non sono cambiati — e invalida ogni strato **dopo** la prima modifica. Ordina le istruzioni da quelle che cambiano meno a quelle che cambiano più spesso:

1. immagine di base e pacchetti di sistema;
2. il manifest delle dipendenze (`requirements.txt`, `package.json` + lock file) e il passo di installazione;
3. il tuo codice sorgente (cambia continuamente).

Con quest'ordine, modificare un file `.py` ricostruisce solo l'ultimo `COPY`, non la lenta installazione delle dipendenze.

## .dockerignore

Il **contesto di build** (la cartella da cui fai la build) viene inviato a Docker. Un file `.dockerignore` ne tiene fuori la spazzatura e i segreti — e quindi anche dall'immagine:

```text norun
.git
node_modules
__pycache__
*.log
.env
dist
```

## Build ed esecuzione

```bash norun
docker build -t my-api:1.0 .
docker run --rm -p 8000:8000 my-api:1.0
```

```quiz id=dk-df-q1 type=single skill=dk-dockerfile
? Quale ordine mantiene in cache l'installazione delle dipendenze quando cambia solo il codice sorgente?
+ COPY package.json package-lock.json → RUN npm ci → COPY . .
- COPY . . → RUN npm ci
- RUN npm ci → COPY package.json
- COPY . . → COPY package.json → RUN npm ci
> Copia prima il manifest, installa, poi copia il sorgente che cambia spesso.
```

```quiz id=dk-df-q2 type=single skill=dk-dockerfile
? Qual è la differenza tra RUN e CMD?
+ RUN viene eseguito in fase di build; CMD è il comando predefinito all'avvio di un container
- RUN avvia il container; CMD costruisce l'immagine
- Sono sinonimi
- CMD si può usare una sola volta per fase di build, RUN mai
> RUN cambia l'immagine; CMD configura come viene eseguita.
```

```exercise
dk-ex-cache
```

> [!SUMMARY]
> - `FROM`, `WORKDIR`, `COPY`, `RUN`, `ENV`, `EXPOSE`, `CMD` costruiscono un'immagine strato per strato.
> - Ordina le istruzioni per la cache: le dipendenze prima del codice sorgente.
> - `.dockerignore` tiene piccolo il contesto di build e i segreti fuori dalle immagini.
