## Variabili d'ambiente e PATH

Ogni processo eredita un insieme di **variabili d'ambiente**. I programmi ne leggono la configurazione (`DATABASE_URL`, `PORT`), e la shell usa `PATH` — un elenco di directory separate da due punti — per trovare i comandi.

```bash
export APP_ENV=staging                  # export: visible to child processes
echo "env is $APP_ENV"
bash -c 'echo "child sees: $APP_ENV"'
GREETING=hi bash -c 'echo "one-off: $GREETING"'   # set only for that command
mkdir -p bin && printf '#!/bin/sh\necho "my tool runs"\n' > bin/mytool && chmod +x bin/mytool
PATH="$PWD/bin:$PATH"
command -v mytool | sed 's#.*/bin/#…/bin/#'
mytool
```

Le impostazioni permanenti vanno nei file di avvio della shell (`~/.bashrc`, `~/.zshrc`) o, per i servizi, nei loro file unit o `.env`.

## Servizi con systemd

Sulla maggior parte dei server Linux, **systemd** avvia e supervisiona i servizi di lunga durata. Un file unit descrive come:

```ini norun
# /etc/systemd/system/api.service
[Unit]
Description=Shop API
After=network.target

[Service]
User=api
WorkingDirectory=/srv/api
EnvironmentFile=/srv/api/.env
ExecStart=/usr/bin/node server.js
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

```bash norun
sudo systemctl daemon-reload
sudo systemctl enable --now api      # start now and at every boot
systemctl status api
journalctl -u api -f                 # follow its logs
```

## Pianificare con cron

`cron` esegue comandi secondo una pianificazione scritta in cinque campi — minuto, ora, giorno del mese, mese, giorno della settimana:

| Espressione | Esegue |
|------------|------|
| `*/15 * * * *` | ogni 15 minuti |
| `0 3 * * *` | ogni giorno alle 03:00 |
| `30 8 * * 1-5` | alle 08:30 nei giorni feriali |
| `0 0 1 * *` | a mezzanotte del 1° di ogni mese |

(`crontab -e` modifica la tua pianificazione; i timer di systemd sono l'alternativa moderna.)

## SSH

SSH apre una shell cifrata su una macchina remota. Usa le **coppie di chiavi** invece delle password: la chiave privata resta sul tuo computer, quella pubblica va nel `~/.ssh/authorized_keys` del server.

```bash norun
ssh-keygen -t ed25519 -C "you@laptop"
ssh-copy-id deploy@server.example.com
ssh deploy@server.example.com
scp backup.tar.gz deploy@server.example.com:/srv/backups/
```

Una voce in `~/.ssh/config` (`Host prod`, `HostName`, `User`, `IdentityFile`) ti permette di scrivere `ssh prod`. Sui server, disattiva l'accesso con password e l'accesso di root appena le chiavi funzionano.

```quiz id=lx-ops-q1 type=single skill=lx-ops
? Quando viene eseguita l'espressione cron `0 */2 * * *`?
+ Al minuto 0 di ogni seconda ora
- Ogni 2 minuti
- Due volte al giorno
- Il 2 di ogni mese
> */2 nel campo delle ore significa ogni seconda ora, al minuto 0.
```

```quiz id=lx-ops-q2 type=truefalse skill=lx-ops
? Una variabile impostata con `NAME=value` (senza export) è visibile ai programmi avviati in seguito da quella shell.
= false
> Solo le variabili esportate vengono passate ai processi figli.
```

```exercise
lx-ex-env
```

> [!SUMMARY]
> - `export` passa le variabili ai processi figli; `PATH` decide quale programma esegue il nome di un comando.
> - Le unit di systemd eseguono e riavviano i servizi; `journalctl` mostra i loro log.
> - I cinque campi di cron pianificano i job; le chiavi SSH danno un accesso remoto sicuro.
