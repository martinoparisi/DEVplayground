## Who may do what

Every file has an **owner**, a **group** and three permission sets — for the owner, the group and everyone else — each made of **r**ead, **w**rite and e**x**ecute. `ls -l` shows them as `-rwxr-x---`: the first character is the type (`-` file, `d` directory), then three triples.

As numbers, r = 4, w = 2, x = 1, summed per triple: `rwx` = 7, `r-x` = 5, `r--` = 4. So `chmod 750 file` means owner rwx, group r-x, others nothing.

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

For directories, `x` means "may enter" and `r` "may list". `chown user:group file` changes ownership (root only). Sensitive files such as SSH keys must be readable only by their owner (`chmod 600`).

## Processes

Every running program is a **process** with a PID. `ps aux` lists them, `top`/`htop` show live usage, and **signals** control them: `kill PID` sends SIGTERM (please stop), `kill -9 PID` SIGKILL (stop now, no cleanup), Ctrl-C sends SIGINT.

```bash
sleep 30 &                                # & runs it in the background
pid=$!                                    # PID of the last background job
kill -0 "$pid" && echo "sleep is running"
kill "$pid"                               # SIGTERM
wait "$pid" 2>/dev/null
echo "exit status $? (128 + 15 = terminated by SIGTERM)"
```

In an interactive shell, `jobs` lists background jobs, `fg` brings one to the foreground and Ctrl-Z suspends the current one. To keep a program running after you log out, use a service manager (lesson 4), `nohup`, or `tmux`.

```quiz id=lx-perm-q1 type=single skill=lx-permissions
? Which permissions does `chmod 640 secrets.env` set?
+ owner rw-, group r--, others ---
- owner rwx, group r--, others ---
- owner rw-, group rw-, others r--
- everyone can read
> 6 = rw, 4 = r, 0 = nothing.
```

```quiz id=lx-perm-q2 type=single skill=lx-permissions
? A process ignores `kill PID`. What forces it to stop?
+ `kill -9 PID` (SIGKILL)
- `kill -0 PID`
- `chmod -x PID`
- Restarting the terminal
> SIGKILL can't be caught or ignored (use it as a last resort: no cleanup happens).
```

```exercise
lx-ex-permissions
```

> [!SUMMARY]
> - Permissions: owner/group/others × r/w/x; numeric (750) or symbolic (`u+x`).
> - Processes have PIDs; signals (TERM, KILL, INT) control them.
> - `&`, `$!`, `jobs`, `fg`, `wait` manage background work.
