## Environment variables and PATH

Every process inherits a set of **environment variables**. Programs read configuration from them (`DATABASE_URL`, `PORT`), and the shell uses `PATH` — a colon-separated list of directories — to find commands.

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

Persistent settings go in shell startup files (`~/.bashrc`, `~/.zshrc`) or, for services, in their unit or `.env` files.

## Services with systemd

On most Linux servers, **systemd** starts and supervises long-running services. A unit file describes how:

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

## Scheduling with cron

`cron` runs commands on a schedule written as five fields — minute, hour, day of month, month, day of week:

| Expression | Runs |
|------------|------|
| `*/15 * * * *` | every 15 minutes |
| `0 3 * * *` | every day at 03:00 |
| `30 8 * * 1-5` | 08:30 on weekdays |
| `0 0 1 * *` | midnight on the 1st of each month |

(`crontab -e` edits your schedule; systemd timers are the modern alternative.)

## SSH

SSH opens an encrypted shell on a remote machine. Use **key pairs** instead of passwords: the private key stays on your computer, the public key goes into the server's `~/.ssh/authorized_keys`.

```bash norun
ssh-keygen -t ed25519 -C "you@laptop"
ssh-copy-id deploy@server.example.com
ssh deploy@server.example.com
scp backup.tar.gz deploy@server.example.com:/srv/backups/
```

A `~/.ssh/config` entry (`Host prod`, `HostName`, `User`, `IdentityFile`) lets you type `ssh prod`. On servers, disable password logins and root login once keys work.

```quiz id=lx-ops-q1 type=single skill=lx-ops
? When does the cron expression `0 */2 * * *` run?
+ At minute 0 of every second hour
- Every 2 minutes
- Twice a day
- On the 2nd of every month
> */2 in the hour field means every second hour, at minute 0.
```

```quiz id=lx-ops-q2 type=truefalse skill=lx-ops
? A variable set with `NAME=value` (without export) is visible to programs started afterwards from that shell.
= false
> Only exported variables are passed to child processes.
```

```exercise
lx-ex-env
```

> [!SUMMARY]
> - `export` passes variables to child processes; `PATH` decides which program a command name runs.
> - systemd units run and restart services; `journalctl` shows their logs.
> - cron's five fields schedule jobs; SSH keys give secure remote access.
