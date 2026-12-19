## Impacchettamento

Un'app Electron distribuisce la propria copia di Chromium e Node, impacchettata per piattaforma: un `.app`/`.dmg` per macOS, un installer per Windows, `.deb`/`.rpm`/AppImage per Linux. **Electron Forge** (ufficiale) o **electron-builder** gestiscono impacchettamento, icone e installer.

```bash norun
npm init electron-app@latest my-notes -- --template=vite
cd my-notes
npm start            # run in development
npm run make         # build installers for the current platform into out/make
```

## Firma del codice

I sistemi operativi avvisano (o bloccano) le app non firmate. macOS richiede un certificato Developer ID **e la notarizzazione** di Apple; Windows usa i certificati Authenticode. La firma dimostra che l'aggiornamento che scarichi arriva davvero dallo sviluppatore — essenziale per gli aggiornamenti automatici.

## Aggiornamenti automatici e versioni

Le app controllano un feed (GitHub Releases, un bucket S3, un server personalizzato) in cerca di una versione più nuova, la scaricano in background e la installano al riavvio. Decidere «è più nuova?» significa confrontare correttamente le **versioni semantiche** — `MAJOR.MINOR.PATCH` con un tag di pre-release facoltativo — cosa che il semplice confronto tra stringhe sbaglia:

```js
console.log("1.10.0" > "1.9.0");   // false! strings compare character by character

const parse = v => v.replace(/^v/, "").split("-")[0].split(".").map(Number);
function isNewer(candidate, current) {
  const [a, b] = [parse(candidate), parse(current)];
  for (let i = 0; i < 3; i++) if (a[i] !== b[i]) return a[i] > b[i];
  return false;
}
console.log(isNewer("1.10.0", "1.9.0"), isNewer("v2.0.0", "2.0.0"), isNewer("1.2.3", "1.2.10"));
```

Le pre-release (`2.0.0-beta.1`) vengono **prima** della versione finale (`2.0.0`) — lo gestirai nell'esercizio.

## Dimensioni e prestazioni

Ogni app Electron porta con sé circa 100 MB di runtime, e ogni finestra è un renderer Chromium. Mantieni veloce l'avvio (carica i moduli in modo pigro, evita l'I/O sincrono nel processo main), e valuta alternative come Tauri (webview di sistema + Rust) quando le dimensioni contano.

```quiz id=el-ship-q1 type=single skill=el-shipping
? Perché in JavaScript `"1.10.0" > "1.9.0"` è false?
+ Le stringhe si confrontano carattere per carattere, e al terzo carattere "1" < "9"
- JavaScript non sa confrontare le stringhe
- Perché 1.10 è uguale a 1.1
> Le versioni vanno confrontate numericamente, parte per parte.
```

```quiz id=el-ship-q2 type=truefalse skill=el-shipping
? Su macOS, distribuire un'app Electron fuori dall'App Store senza firma e notarizzazione porta Gatekeeper a bloccarla o a mostrare un avviso.
= true
> La firma Developer ID più la notarizzazione servono per un'installazione senza intoppi.
```

```exercise
el-ex-semver
```

> [!SUMMARY]
> - Forge/electron-builder impacchettano le app per piattaforma; `npm run make` costruisce gli installer.
> - Firma (e su macOS notarizza) i rilasci; gli aggiornamenti automatici si basano sulle firme.
> - Confronta le versioni semantiche numericamente; le pre-release vengono prima dei rilasci.
