## Perché i container

«Sulla mia macchina funziona» succede perché i programmi dipendono dal loro ambiente: le librerie del sistema operativo, la versione del linguaggio, i file di configurazione. Un **container** impacchetta un programma *insieme* al suo ambiente e lo esegue isolato dall'host, allo stesso modo ovunque — sul tuo Mac, sul portatile Linux di un collega, su un runner di CI o su un server nel cloud.

I container non sono macchine virtuali: condividono il kernel dell'host e isolano solo processi, file e rete, quindi partono in millisecondi e usano poca memoria. (Su macOS, Docker Desktop, OrbStack o Colima eseguono una piccola VM Linux in cui vivono i container.)

## Il vocabolario

| Termine | Significato |
|------|---------|
| **Immagine** | modello di sola lettura: una pila di strati di file system + metadati (comando predefinito, ambiente, porte) |
| **Container** | un'istanza in esecuzione di un'immagine, con il proprio strato scrivibile |
| **Registry** | dove le immagini vengono conservate e condivise (Docker Hub, GitHub Container Registry) |
| **Tag** | un'etichetta di versione: `postgres:16-alpine`, `node:22` |
| **Volume** | spazio di archiviazione persistente che sopravvive ai container |

## I comandi di tutti i giorni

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

- `-d` esegue in background, `--name` dà un nome stabile.
- `-p 5432:5432` collega una porta dell'host a una porta del container.
- `-v pgdata:/path` monta un volume con nome; `-v "$PWD":/app` monta una cartella dell'host (un «bind mount»).
- `-e KEY=value` imposta variabili d'ambiente — il modo standard per configurare le app nei container.

> [!NOTE] Docker in Dev Playground
> Dev Playground stesso può usare Docker: il codice Go, Rust e PHP gira in container protetti quando quelle toolchain non sono installate, e i corsi di PostgreSQL/MySQL eseguono server veri in container. Quei container **non hanno rete**, hanno capability ridotte e limiti di memoria/CPU — gli stessi flag che incontrerai nella lezione 3.

I comandi qui sopra richiedono Docker sulla tua macchina e internet per scaricare le immagini, quindi eseguili nel tuo terminale. In questo corso, i Dockerfile e i file Compose che scrivi vengono controllati dal verificatore integrato di Dev Playground.

```quiz id=dk-basics-q1 type=single skill=dk-basics
? Che fine fanno i file scritti dentro un container (non in un volume) quando il container viene rimosso?
+ Vengono cancellati insieme allo strato scrivibile del container
- Vengono salvati nell'immagine
- Vengono spostati nella cartella home dell'host
- Vengono caricati sul registry
> I dati persistenti vanno nei volumi o nei bind mount.
```

```quiz id=dk-basics-q2 type=single skill=dk-basics
? `docker run -p 8080:3000 my-api` — quale porta apri nel browser?
+ http://localhost:8080
- http://localhost:3000
- Funzionano entrambe
- Nessuna: -p espone solo UDP
> Il formato è host:container; l'app ascolta sulla 3000 all'interno, raggiungibile sulla 8080 dall'esterno.
```

```exercise
dk-ex-first-dockerfile
```

> [!SUMMARY]
> - Le immagini sono modelli a strati; i container sono istanze in esecuzione; i registry condividono le immagini.
> - `run`, `ps`, `logs`, `exec`, `stop`, `rm` gestiscono i container; `-p`, `-v`, `-e` li configurano.
> - Tieni i dati persistenti nei volumi.
