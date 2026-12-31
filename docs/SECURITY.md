# Security model

Learners run arbitrary code. Dev Playground distinguishes three execution kinds:

| Kind | Used by | Isolation |
|------|---------|-----------|
| **Educational simulation** | Git Lab | Pure Swift model in memory — nothing executes. |
| **In-process, restricted** | SQL (SQLite) | Separate in-memory or app-owned database; `ATTACH`/`DETACH` denied by an authorizer and `SQLITE_LIMIT_ATTACHED = 0` (this also blocks `VACUUM INTO`); extension loading never enabled; `trusted_schema = OFF`; progress-handler time limit and Stop. |
| **Sandboxed process** (default) | Python, JS, TS, C, C++, Swift, Java, Kotlin, Go, Rust, PHP, Bash, Assembly | See below. |
| **Host process** (opt-in) | Same runtimes | Only after explicit consent in Settings › Security; limits still apply. |
| **Container** (optional) | Go, Rust, PHP without local toolchains | Docker container: `--network none`, `--cap-drop ALL`, `no-new-privileges`, read-only root, tmpfs `/tmp`, memory/CPU/PID limits, removed after the run. |
| **Database servers** (optional) | PostgreSQL, MySQL | Long-lived containers with `--network none`; learner SQL runs as an unprivileged `learner` account limited to `dp_*` databases; psql meta-commands and mysql client commands are rejected before anything is sent. |
| **Terminal** | Playground › Terminal | An interactive bash on a pseudo-terminal under the same Seatbelt profile, in the workspace folder; a watchdog stops programs that exceed the memory limit. |

Web content (HTML/CSS/JS previews and web exercise checks) runs inside WebKit's own sandboxed content process with a non-persistent data store.

## Sandboxed processes

Each run gets a fresh directory under the user temp folder (`DevPlaygroundRuns/<uuid>`, mode 0700), deleted afterwards. The command is:

```
/bin/sh -c 'ulimit -c 0; ulimit -t <cpu>; ulimit -f <~100MB>; exec "$@"' \
    /usr/bin/sandbox-exec -p <profile> <tool> <args>
```

The Seatbelt profile (`SandboxPolicy.profile`):

- `(deny default)` baseline with `bsd.sb` imported;
- **no network** (`(deny network*)`), with two narrow exceptions: Unix-domain sockets inside the run directory (so Node/Python servers can be exercised locally) and outbound connections to the two loopback ports of Dev Playground's own practice server (REST/GraphQL and WebSocket), advertised as `PRACTICE_API` / `PRACTICE_WS`;
- **writes only** inside the run directory (plus `/dev/null`, `/dev/tty`…);
- **reads** of system locations allowed (toolchains need them), but the **home folder is denied** except toolchain folders (`~/.rustup`, `~/.cargo`, `~/go`, uv/pyenv/nvm/deno/bun/sdkman…) and Dev Playground's `Environments` folder (optional Python packages, Kotlin compiler);
- only a short allow-list of Mach services (directory lookups, logging, preferences) — no LaunchServices, AppleEvents or pasteboard, so code cannot open apps or script other processes;
- signals and process info only within the same sandbox.

`HOME` and `TMPDIR` point into the run directory, so tools write caches there.

`ProcessRunner` adds: own process group (Stop/timeout kill the whole tree with SIGKILL), wall-clock limit, memory limit on the summed physical footprint of the group, output cap, `F_SETNOSIGPIPE` on stdin and `SIGPIPE` ignored in the app.

Covered by tests: home folder unreadable, writes outside the workspace blocked, network blocked (internet unreachable, practice server reachable), Unix-socket servers allowed only in the run directory, infinite loops time out, memory bombs and output floods killed, cancellation stops child processes, workspace deleted, path traversal in file names rejected, SQL `ATTACH`/`VACUUM INTO` blocked, containers without network and cleaned up after timeouts, learner SQL unable to `SET ROLE` or create databases, terminal confined to its folder with working Ctrl-C.

## Known limits (honest)

- `sandbox-exec` is deprecated by Apple. It still works on current macOS and is what several developer tools rely on, but it could disappear; the app reports "sandbox unavailable" instead of silently running unsandboxed.
- System files are readable from the sandbox (needed by compilers). The sandbox protects your data and network, not the confidentiality of the OS itself.
- There is no per-sandbox process-count limit (`RLIMIT_NPROC` is per user on macOS). Fork bombs are contained by the CPU/time limits and the process-group kill, but can briefly load the machine.
- Memory is enforced by polling (every 200 ms); a very fast allocation burst can exceed the limit briefly before the kill.
- The sandbox is defence in depth for learning code. It is **not** a guarantee against deliberately malicious software; don't paste untrusted code you wouldn't run otherwise.
- Container runs depend on the Docker engine's own isolation; Dev Playground never starts Docker and never pulls an image without confirmation.
- Swift macros (`@Observable`, `#Preview`) can't run inside the sandbox: the compiler's plugin server refuses to start a nested sandbox. The SwiftUI course shows such code as non-runnable.

## Network

- The **practice server** listens on 127.0.0.1 only (random ports), keeps its data in memory and is reset before every exercise test. It serves REST resources, `/graphql` (graphql-js in JavaScriptCore) and a broadcast WebSocket.
- The **API playground** sends exactly the requests the learner types, only when they press Send/Connect.
- **Downloads** happen only after confirmation: Docker images (`docker pull`), Python packages from PyPI (via uv or pip into `Environments/python`), and the Kotlin compiler (a pinned GitHub release whose SHA-256 is verified before unpacking).
- Web previews load the bundled libraries from `dplib://` (React, React Native for Web, Sucrase, graphql-js, Tailwind) — no CDN.

## Data handling

All data is local. No telemetry, no accounts, and no network requests by the app itself beyond the explicit actions above. Backups and exports are written only where the user chooses.
