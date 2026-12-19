## A browser and Node in one app

Electron bundles Chromium (to draw your UI with HTML/CSS/JS) and Node.js (to access files, processes and the OS). VS Code, Slack, Discord, Figma's desktop app and many more are built with it.

An Electron app runs several **processes**:

| Process | Runs | Can access |
|---------|------|-----------|
| **main** (one) | `main.js`, Node.js | windows, menus, the file system, native dialogs, the OS |
| **renderer** (one per window) | your web page | the DOM; *no* Node APIs (by default) |
| **preload** (per window) | a script that runs before the page | a limited bridge between both worlds |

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

## The lifecycle, simulated

The main process is event-driven: `ready`, `window-all-closed`, `activate`, `before-quit`… The platform-specific rule above (on macOS the app stays alive with no windows) is easy to get wrong, so here it is as plain Node code you can run:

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
? Where should code that reads a file from disk run?
+ In the main process (exposed to the page through a preload bridge)
- Directly in the renderer with `require("fs")`
- In a CSS file
> Renderers are untrusted web content; privileged work belongs to the main process.
```

```quiz id=el-arch-q2 type=truefalse skill=el-architecture
? By Electron convention, on macOS the app keeps running when its last window is closed.
= true
> That's why `window-all-closed` only quits on other platforms, and `activate` re-creates a window.
```

```exercise
el-ex-window-state
```

> [!SUMMARY]
> - Main process = Node + native APIs; renderers = web pages; preload = the bridge.
> - `BrowserWindow` creates windows; the app lifecycle is event-driven.
> - Respect platform conventions (macOS keeps apps alive without windows).
