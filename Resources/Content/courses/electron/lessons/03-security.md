## Why Electron security is special

A web page in a browser can't read your files. An Electron renderer *could*, if configured carelessly — and then any cross-site-scripting bug, malicious ad or compromised dependency becomes remote code execution on the user's computer. Electron's defaults are safe today; the danger is turning them off.

## The checklist

| Setting / practice | Safe value | Why |
|--------------------|-----------|-----|
| `contextIsolation` | `true` (default) | the preload runs in a separate JS world; the page can't modify the bridge |
| `nodeIntegration` | `false` (default) | the page can't `require("child_process")` |
| `sandbox` | `true` (default) | renderers run in Chromium's OS-level sandbox |
| `webSecurity` | `true` | keeps the same-origin policy |
| `allowRunningInsecureContent` | `false` | no HTTP scripts in HTTPS pages |
| Remote content | load only your own files/HTTPS origins | never `loadURL` arbitrary user input |
| Navigation | block with `will-navigate` / `setWindowOpenHandler` | links can't open untrusted sites inside your app |
| Content Security Policy | `default-src 'self'` | blocks injected and inline scripts |
| `shell.openExternal` | only `https:` URLs you validate | `file:` or custom schemes can launch programs |

```js norun
const win = new BrowserWindow({
  webPreferences: {
    preload: path.join(__dirname, "preload.js"),
    contextIsolation: true,
    nodeIntegration: false,
    sandbox: true,
  },
});

win.webContents.setWindowOpenHandler(({ url }) => {
  if (new URL(url).protocol === "https:") shell.openExternal(url);   // open in the real browser
  return { action: "deny" };                                         // never inside the app
});
win.webContents.on("will-navigate", event => event.preventDefault());
```

```html norun
<meta http-equiv="Content-Security-Policy" content="default-src 'self'; img-src 'self' data:">
```

## Auditing a configuration

Security reviews are easier when settings are checked by code. The idea, in plain Node:

```js
const rules = [
  [w => w.contextIsolation === false, "contextIsolation must stay enabled"],
  [w => w.nodeIntegration === true, "nodeIntegration exposes Node to web content"],
  [w => w.sandbox === false, "the renderer sandbox is disabled"],
  [w => w.webSecurity === false, "webSecurity is disabled"],
];

function audit(webPreferences) {
  return rules.filter(([bad]) => bad(webPreferences)).map(([, message]) => message);
}

console.log(audit({ contextIsolation: true, sandbox: true }));
console.log(audit({ nodeIntegration: true, contextIsolation: false }));
```

(Electron's own tooling, such as Electronegativity, performs this kind of static check on real projects.)

```quiz id=el-sec-q1 type=multiple skill=el-security
? Which settings make a renderer dangerous if it displays untrusted content?
+ `nodeIntegration: true`
+ `contextIsolation: false`
+ `sandbox: false`
- `contextIsolation: true`
> The safe defaults are nodeIntegration off, contextIsolation on, sandbox on.
```

```quiz id=el-sec-q2 type=single skill=el-security
? A chat message contains a link. How should the app open it?
+ Validate it's https and open it with shell.openExternal, denying in-app navigation
- Navigate the current window to it
- Pass it to child_process.exec("open " + url)
> Opening links in the system browser keeps untrusted sites out of your privileged app.
```

```exercise
el-ex-security-audit
```

> [!SUMMARY]
> - Keep contextIsolation, sandbox and webSecurity on; nodeIntegration off.
> - Load only your own content, block navigation and window.open, validate external links.
> - Add a strict Content Security Policy and audit configurations automatically.
