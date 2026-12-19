## Two worlds that must talk

The renderer can't touch the file system, and the main process can't touch the DOM. They communicate with **IPC** (inter-process communication): asynchronous messages over named channels.

The safe pattern has three parts:

```js norun
// preload.js — expose a small, explicit API to the page
const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("notes", {
  list: () => ipcRenderer.invoke("notes:list"),
  save: (title, text) => ipcRenderer.invoke("notes:save", { title, text }),
  onChanged: callback => ipcRenderer.on("notes:changed", (_event, count) => callback(count)),
});
```

```js norun
// main.js — handle requests, validate everything
ipcMain.handle("notes:save", async (event, payload) => {
  if (typeof payload?.title !== "string" || payload.title.length > 100) throw new Error("invalid title");
  await fs.writeFile(path.join(notesDir, safeName(payload.title)), String(payload.text ?? ""));
  return { ok: true };
});
```

```js norun
// renderer (the web page)
const result = await window.notes.save("Groceries", "milk, eggs");
```

- `invoke`/`handle` is request–response: the renderer awaits the handler's return value (or its error).
- `send`/`on` is fire-and-forget, e.g. the main process notifying windows (`win.webContents.send(...)`).
- Never expose `ipcRenderer` itself to the page — expose specific functions.

## Validate in main

The renderer displays web content, which may be compromised (an XSS bug, a malicious link). Treat every IPC message as untrusted input: check types, sizes and allowed values in the main process before acting.

Here is the router idea behind `ipcMain.handle`, runnable in Node:

```js
const handlers = new Map();
const handle = (channel, fn) => handlers.set(channel, fn);

async function invoke(channel, ...args) {
  const fn = handlers.get(channel);
  if (!fn) return { error: `No handler registered for '${channel}'` };
  try {
    return { result: await fn({ sender: "window-1" }, ...args) };
  } catch (error) {
    return { error: error.message };
  }
}

const notes = new Map();
handle("notes:save", (event, payload) => {
  if (typeof payload?.title !== "string" || !payload.title.trim()) throw new Error("invalid title");
  notes.set(payload.title, String(payload.text ?? ""));
  return notes.size;
});
handle("notes:list", () => [...notes.keys()].sort());

console.log(await invoke("notes:save", { title: "Ideas", text: "…" }));
console.log(await invoke("notes:save", { title: 42 }));
console.log(await invoke("notes:list"));
console.log(await invoke("fs:readAnyFile", "/etc/passwd"));
```

```quiz id=el-ipc-q1 type=single skill=el-ipc
? Which IPC pair returns a result to the renderer?
+ `ipcRenderer.invoke` + `ipcMain.handle`
- `ipcRenderer.send` + `ipcMain.on`
- `window.postMessage` + `process.on`
> invoke/handle is promise-based request–response.
```

```quiz id=el-ipc-q2 type=single skill=el-ipc
? What should a preload script expose?
+ A few specific functions (e.g. `notes.save`) that call fixed IPC channels
- The whole `ipcRenderer` object
- `require` so the page can load any module
> A narrow API limits what compromised page code could do.
```

```exercise
el-ex-ipc-router
```

> [!SUMMARY]
> - Renderer ↔ main communication uses IPC channels; `invoke`/`handle` for request–response.
> - The preload exposes a minimal API with `contextBridge.exposeInMainWorld`.
> - Validate every message in the main process: renderers are untrusted.
