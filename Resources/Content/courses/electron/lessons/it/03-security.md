## Perché la sicurezza in Electron è speciale

Una pagina web in un browser non può leggere i tuoi file. Un renderer Electron *potrebbe*, se configurato con poca attenzione — e allora qualsiasi bug di cross-site scripting, pubblicità malevola o dipendenza compromessa diventa esecuzione di codice remoto sul computer dell'utente. Oggi i valori predefiniti di Electron sono sicuri; il pericolo è disattivarli.

## La lista di controllo

| Impostazione / pratica | Valore sicuro | Perché |
|--------------------|-----------|-----|
| `contextIsolation` | `true` (predefinito) | il preload gira in un mondo JS separato; la pagina non può modificare il ponte |
| `nodeIntegration` | `false` (predefinito) | la pagina non può fare `require("child_process")` |
| `sandbox` | `true` (predefinito) | i renderer girano nella sandbox di Chromium a livello di sistema operativo |
| `webSecurity` | `true` | mantiene la same-origin policy |
| `allowRunningInsecureContent` | `false` | niente script HTTP nelle pagine HTTPS |
| Contenuti remoti | carica solo i tuoi file/origini HTTPS | mai `loadURL` di input arbitrario dell'utente |
| Navigazione | bloccala con `will-navigate` / `setWindowOpenHandler` | i link non possono aprire siti non fidati dentro la tua app |
| Content Security Policy | `default-src 'self'` | blocca gli script iniettati e in linea |
| `shell.openExternal` | solo URL `https:` che hai validato | `file:` o schemi personalizzati possono avviare programmi |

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

## Verificare una configurazione

Le revisioni di sicurezza sono più facili quando le impostazioni vengono controllate dal codice. L'idea, in Node semplice:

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

(Gli strumenti dell'ecosistema Electron, come Electronegativity, eseguono questo tipo di controllo statico sui progetti reali.)

```quiz id=el-sec-q1 type=multiple skill=el-security
? Quali impostazioni rendono pericoloso un renderer se mostra contenuti non fidati?
+ `nodeIntegration: true`
+ `contextIsolation: false`
+ `sandbox: false`
- `contextIsolation: true`
> I valori predefiniti sicuri sono nodeIntegration disattivato, contextIsolation attivo, sandbox attiva.
```

```quiz id=el-sec-q2 type=single skill=el-security
? Un messaggio di chat contiene un link. Come dovrebbe aprirlo l'app?
+ Verificare che sia https e aprirlo con shell.openExternal, impedendo la navigazione dentro l'app
- Navigare con la finestra corrente verso il link
- Passarlo a child_process.exec("open " + url)
> Aprire i link nel browser di sistema tiene i siti non fidati fuori dalla tua app privilegiata.
```

```exercise
el-ex-security-audit
```

> [!SUMMARY]
> - Tieni attivi contextIsolation, sandbox e webSecurity; nodeIntegration disattivato.
> - Carica solo i tuoi contenuti, blocca la navigazione e window.open, valida i link esterni.
> - Aggiungi una Content Security Policy rigorosa e verifica automaticamente le configurazioni.
