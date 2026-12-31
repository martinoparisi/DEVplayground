## JavaScript, but on the server

Node.js runs JavaScript with Google's V8 engine outside the browser. There is no `document` or `window`; instead you get modules for files, networking, processes and cryptography. It is the runtime behind countless APIs, build tools (Vite, webpack) and CLIs.

```js
import os from "node:os";
import { randomUUID } from "node:crypto";

console.log(`Node ${process.version} on ${process.platform}/${process.arch}`);
console.log(`${os.cpus().length} CPU cores, ${(os.totalmem() / 2 ** 30).toFixed(1)} GB RAM`);
console.log("A random id:", randomUUID().length, "characters");
console.log("Working directory exists:", process.cwd().length > 0);
```

`node:` marks a **built-in** module. `import … from` is ECMAScript-module syntax (ESM), the modern standard; older code uses `const fs = require("fs")` (CommonJS). Both still work.

## Your own modules

Every file is a module with its own scope. `export` makes things visible; `import` brings them in. In a real project, `math.js` and `main.js` would be separate files:

```js
// math.js would contain:
export function mean(values) {
  return values.reduce((a, b) => a + b, 0) / values.length;
}
export const PI2 = Math.PI * 2;

// main.js would import it with: import { mean, PI2 } from "./math.js";
console.log(mean([2, 4, 9]), PI2.toFixed(3));
```

The Code playground supports multi-file workspaces, so you can try real imports there.

## process: arguments, environment and exit codes

```js
const args = process.argv.slice(2);              // what follows `node main.js`
const mode = process.env.NODE_ENV ?? "development";
console.log({ args, mode, practiceApi: Boolean(process.env.PRACTICE_API) });

if (args.includes("--fail")) {
  console.error("Something went wrong");       // stderr
  process.exitCode = 1;                        // non-zero = failure for the shell
}
```

## npm and package.json

`npm init` creates a `package.json` describing your project: name, version, `scripts` (like `"test": "node --test"`), and **dependencies** installed into `node_modules` with `npm install express`. `package-lock.json` pins exact versions so every install is identical. (Installing packages needs the internet; the sandboxed playground only has Node's built-in modules.)

```json norun
{
  "name": "todo-api",
  "version": "1.0.0",
  "type": "module",
  "scripts": { "start": "node server.js", "test": "node --test" },
  "dependencies": { "express": "^5.1.0" }
}
```

`"type": "module"` tells Node to treat `.js` files as ES modules.

```quiz id=node-mod-q1 type=single skill=node-modules
? What does `process.exitCode = 2` do?
+ The process exits with status 2 when it finishes, signalling failure to the shell
- It stops the program immediately
- It sets the number of CPU cores
- Nothing: exit codes only exist in C
> exitCode is used when the event loop empties; `process.exit(2)` would stop immediately.
```

```quiz id=node-mod-q2 type=truefalse skill=node-modules
? `package-lock.json` records the exact installed versions so other machines get the same dependency tree.
= true
> package.json allows ranges (^5.1.0); the lock file pins what was actually installed.
```

```exercise
node-ex-env-config
```

> [!SUMMARY]
> - Node runs JS with built-in modules (`node:fs`, `node:http`, `node:crypto`…).
> - ES modules use `import`/`export`; `process` exposes args, env and exit codes.
> - npm manages dependencies through package.json and the lock file.
