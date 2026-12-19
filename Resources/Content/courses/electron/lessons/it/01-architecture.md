## Un browser e Node in un'unica app

Electron include Chromium (per disegnare la tua UI con HTML/CSS/JS) e Node.js (per accedere a file, processi e sistema operativo). VS Code, Slack, Discord, l'app desktop di Figma e molte altre sono costruite con esso.

Un'app Electron esegue diversi **processi**:

| Processo | Esegue | Può accedere a |
|---------|------|-----------|
| **main** (uno) | `main.js`, Node.js | finestre, menu, il file system, finestre di dialogo native, il sistema operativo |
| **renderer** (uno per finestra) | la tua pagina web | il DOM; *nessuna* API di Node (per default) |
| **preload** (per finestra) | uno script eseguito prima della pagina | un ponte limitato tra i due mondi |

```js norun
// main.js — the main process
const { app, BrowserWindow } = require("electron");
const path = require("node:path");

function createWindow() {
  const win = new BrowserWindow({
    width: 1000,
    height: 700,
    webPreferences: { preload: path.join(__dirname, "preload.js") },  // contextIsolation and sandbox are on by default
  });
  win.loadFile("index.html");
}

app.whenReady().then(() => {
  createWindow();
  app.on("activate", () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });  // macOS dock click
});

app.on("window-all-closed", () => { if (process.platform !== "darwin") app.quit(); });          // macOS apps stay open
```

## Il ciclo di vita, simulato

Il processo main è guidato dagli eventi: `ready`, `window-all-closed`, `activate`, `before-quit`… La regola specifica della piattaforma vista sopra (su macOS l'app resta attiva senza finestre) è facile da sbagliare, quindi eccola come semplice codice Node che puoi eseguire:

```js
import { EventEmitter } from "node:events";

function simulate(platform) {
  const app = new EventEmitter();
  const windows = new Set();
  let running = true;
  const log = [];
  const createWindow = () => { windows.add(windows.size + 1); log.push(`window ${windows.size}`); };

  app.on("ready", createWindow);
  app.on("window-all-closed", () => { if (platform !== "darwin") { running = false; log.push("quit"); } });
  app.on("activate", () => { if (windows.size === 0) createWindow(); });

  app.emit("ready");
  windows.clear();
  app.emit("window-all-closed");
  if (running) app.emit("activate");        // user clicks the Dock icon
  return `${platform}: ${log.join(" → ")}`;
}

console.log(simulate("darwin"));
console.log(simulate("win32"));
```

```quiz id=el-arch-q1 type=single skill=el-architecture
? Dove dovrebbe girare il codice che legge un file dal disco?
+ Nel processo main (esposto alla pagina tramite un ponte nel preload)
- Direttamente nel renderer con `require("fs")`
- In un file CSS
> I renderer sono contenuti web non fidati; il lavoro privilegiato spetta al processo main.
```

```quiz id=el-arch-q2 type=truefalse skill=el-architecture
? Per convenzione di Electron, su macOS l'app continua a girare quando viene chiusa la sua ultima finestra.
= true
> Per questo `window-all-closed` chiude l'app solo sulle altre piattaforme, e `activate` ricrea una finestra.
```

```exercise
el-ex-window-state
```

> [!SUMMARY]
> - Processo main = Node + API native; renderer = pagine web; preload = il ponte.
> - `BrowserWindow` crea le finestre; il ciclo di vita dell'app è guidato dagli eventi.
> - Rispetta le convenzioni della piattaforma (macOS mantiene attive le app senza finestre).
