## Due mondi che devono parlarsi

Il renderer non può toccare il file system, e il processo main non può toccare il DOM. Comunicano con l'**IPC** (comunicazione tra processi): messaggi asincroni su canali con un nome.

Lo schema sicuro ha tre parti:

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

- `invoke`/`handle` è richiesta–risposta: il renderer aspetta il valore restituito dal gestore (o il suo errore).
- `send`/`on` è «invia e dimentica», per esempio il processo main che avvisa le finestre (`win.webContents.send(...)`).
- Non esporre mai alla pagina `ipcRenderer` stesso — esponi funzioni specifiche.

## Valida nel main

Il renderer mostra contenuti web, che potrebbero essere compromessi (un bug XSS, un link malevolo). Tratta ogni messaggio IPC come input non fidato: controlla tipi, dimensioni e valori ammessi nel processo main prima di agire.

Ecco l'idea del router dietro `ipcMain.handle`, eseguibile in Node:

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
? Quale coppia IPC restituisce un risultato al renderer?
+ `ipcRenderer.invoke` + `ipcMain.handle`
- `ipcRenderer.send` + `ipcMain.on`
- `window.postMessage` + `process.on`
> invoke/handle è richiesta–risposta basata sulle promise.
```

```quiz id=el-ipc-q2 type=single skill=el-ipc
? Che cosa dovrebbe esporre uno script di preload?
+ Poche funzioni specifiche (per esempio `notes.save`) che chiamano canali IPC fissi
- L'intero oggetto `ipcRenderer`
- `require` così la pagina può caricare qualsiasi modulo
> Un'API ristretta limita ciò che potrebbe fare il codice di una pagina compromessa.
```

```exercise
el-ex-ipc-router
```

> [!SUMMARY]
> - La comunicazione renderer ↔ main usa canali IPC; `invoke`/`handle` per richiesta–risposta.
> - Il preload espone un'API minima con `contextBridge.exposeInMainWorld`.
> - Valida ogni messaggio nel processo main: i renderer non sono fidati.
