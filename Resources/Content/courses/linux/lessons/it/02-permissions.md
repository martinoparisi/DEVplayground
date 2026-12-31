## Chi può fare cosa

Ogni file ha un **proprietario**, un **gruppo** e tre insiemi di permessi — per il proprietario, per il gruppo e per tutti gli altri — ciascuno fatto di lettura (**r**ead), scrittura (**w**rite) ed esecuzione (e**x**ecute). `ls -l` li mostra come `-rwxr-x---`: il primo carattere è il tipo (`-` file, `d` directory), poi tre terne.

In numeri, r = 4, w = 2, x = 1, sommati per terna: `rwx` = 7, `r-x` = 5, `r--` = 4. Quindi `chmod 750 file` significa proprietario rwx, gruppo r-x, altri niente.

```bash
echo 'echo "deploying…"' > deploy.sh
ls -l deploy.sh | cut -c1-10
chmod 750 deploy.sh
ls -l deploy.sh | cut -c1-10
./deploy.sh
chmod u-x deploy.sh                      # symbolic form: remove execute from the user
./deploy.sh 2>&1 | sed 's/.*deploy.sh/deploy.sh/' || true
chmod go-rwx,u=rw deploy.sh && ls -l deploy.sh | cut -c1-10
```

Per le directory, `x` significa «può entrare» e `r` «può elencare». `chown utente:gruppo file` cambia la proprietà (solo root). I file sensibili come le chiavi SSH devono essere leggibili solo dal proprietario (`chmod 600`).

## Processi

Ogni programma in esecuzione è un **processo** con un PID. `ps aux` li elenca, `top`/`htop` mostrano l'uso in tempo reale, e i **segnali** li controllano: `kill PID` invia SIGTERM (per favore fermati), `kill -9 PID` SIGKILL (fermati subito, senza pulizia), Ctrl-C invia SIGINT.

```bash
sleep 30 &                                # & runs it in the background
pid=$!                                    # PID of the last background job
kill -0 "$pid" && echo "sleep is running"
kill "$pid"                               # SIGTERM
wait "$pid" 2>/dev/null
echo "exit status $? (128 + 15 = terminated by SIGTERM)"
```

In una shell interattiva, `jobs` elenca i job in background, `fg` ne porta uno in primo piano e Ctrl-Z sospende quello corrente. Per tenere in esecuzione un programma dopo il logout, usa un gestore di servizi (lezione 4), `nohup` o `tmux`.

```quiz id=lx-perm-q1 type=single skill=lx-permissions
? Quali permessi imposta `chmod 640 secrets.env`?
+ proprietario rw-, gruppo r--, altri ---
- proprietario rwx, gruppo r--, altri ---
- proprietario rw-, gruppo rw-, altri r--
- tutti possono leggere
> 6 = rw, 4 = r, 0 = niente.
```

```quiz id=lx-perm-q2 type=single skill=lx-permissions
? Un processo ignora `kill PID`. Che cosa lo costringe a fermarsi?
+ `kill -9 PID` (SIGKILL)
- `kill -0 PID`
- `chmod -x PID`
- Riavviare il terminale
> SIGKILL non si può catturare né ignorare (usalo come ultima risorsa: non avviene nessuna pulizia).
```

```exercise
lx-ex-permissions
```

> [!SUMMARY]
> - Permessi: proprietario/gruppo/altri × r/w/x; numerici (750) o simbolici (`u+x`).
> - I processi hanno un PID; i segnali (TERM, KILL, INT) li controllano.
> - `&`, `$!`, `jobs`, `fg`, `wait` gestiscono il lavoro in background.
