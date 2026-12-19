## JavaScript, ma sul server

Node.js esegue JavaScript con il motore V8 di Google fuori dal browser. Non ci sono `document` né `window`; al loro posto hai moduli per file, rete, processi e crittografia. È il runtime dietro innumerevoli API, strumenti di build (Vite, webpack) e CLI.

```js
import os from "node:os";
import { randomUUID } from "node:crypto";

console.log(`Node ${process.version} on ${process.platform}/${process.arch}`);
console.log(`${os.cpus().length} CPU cores, ${(os.totalmem() / 2 ** 30).toFixed(1)} GB RAM`);
console.log("A random id:", randomUUID().length, "characters");
console.log("Working directory exists:", process.cwd().length > 0);
```

`node:` indica un modulo **integrato**. `import … from` è la sintassi dei moduli ECMAScript (ESM), lo standard moderno; il codice più vecchio usa `const fs = require("fs")` (CommonJS). Funzionano ancora entrambi.

## I tuoi moduli

Ogni file è un modulo con il proprio ambito. `export` rende visibili le cose; `import` le porta dentro. In un progetto reale, `math.js` e `main.js` sarebbero file separati:

```js
// math.js would contain:
export function mean(values) {
  return values.reduce((a, b) => a + b, 0) / values.length;
}
export const PI2 = Math.PI * 2;

// main.js would import it with: import { mean, PI2 } from "./math.js";
console.log(mean([2, 4, 9]), PI2.toFixed(3));
```

Il playground Code supporta spazi di lavoro con più file, quindi lì puoi provare veri import.

## process: argomenti, ambiente e codici di uscita

```js
const args = process.argv.slice(2);              // what follows `node main.js`
const mode = process.env.NODE_ENV ?? "development";
console.log({ args, mode, practiceApi: Boolean(process.env.PRACTICE_API) });

if (args.includes("--fail")) {
  console.error("Something went wrong");       // stderr
  process.exitCode = 1;                        // non-zero = failure for the shell
}
```

## npm e package.json

`npm init` crea un `package.json` che descrive il progetto: nome, versione, `scripts` (come `"test": "node --test"`) e le **dipendenze** installate in `node_modules` con `npm install express`. `package-lock.json` fissa le versioni esatte così ogni installazione è identica. (Installare pacchetti richiede internet; il playground in sandbox ha solo i moduli integrati di Node.)

```json norun
{
  "name": "todo-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "start": "node server.js", "test": "node --test" },
  "dependencies": { "express": "^5.1.0" }
}
```

`"type": "module"` dice a Node di trattare i file `.js` come moduli ES.

```quiz id=node-mod-q1 type=single skill=node-modules
? Che cosa fa `process.exitCode = 2`?
+ Il processo esce con lo stato 2 quando termina, segnalando un fallimento alla shell
- Ferma subito il programma
- Imposta il numero di core della CPU
- Niente: i codici di uscita esistono solo in C
> exitCode viene usato quando l'event loop si svuota; `process.exit(2)` fermerebbe subito.
```

```quiz id=node-mod-q2 type=truefalse skill=node-modules
? `package-lock.json` registra le versioni esatte installate così le altre macchine ottengono lo stesso albero di dipendenze.
= true
> package.json ammette intervalli (^5.1.0); il lock file fissa ciò che è stato effettivamente installato.
```

```exercise
node-ex-env-config
```

> [!SUMMARY]
> - Node esegue JS con moduli integrati (`node:fs`, `node:http`, `node:crypto`…).
> - I moduli ES usano `import`/`export`; `process` espone argomenti, ambiente e codici di uscita.
> - npm gestisce le dipendenze tramite package.json e il lock file.
