---
id: el-ex-security-audit
title: Audit BrowserWindow settings
kind: write
difficulty: intermediate
runtime: node
lesson: el-security
skills: el-security
---
## Description
Write `audit(config)` for an object like `{ webPreferences: {...}, url: "...", csp: "..." }` and return the list of problems, in this order:

1. `contextIsolation` is explicitly `false` → `"contextIsolation disabled"`
2. `nodeIntegration` is `true` → `"nodeIntegration enabled"`
3. `sandbox` is explicitly `false` → `"sandbox disabled"`
4. `webSecurity` is explicitly `false` → `"webSecurity disabled"`
5. `url` uses `http:` → `"insecure URL"` (`file:` and `https:` are fine)
6. `csp` is missing, or doesn't contain `default-src` → `"missing CSP"`; if it allows `'unsafe-inline'` or `'unsafe-eval'` → `"unsafe CSP"`

Missing `webPreferences` values use Electron's safe defaults.

## Objective
Encode a security checklist as code.

## Starter
```javascript
function audit(config) {
  return [];
}
```

## Solution
```javascript
function audit({ webPreferences = {}, url = "", csp } = {}) {
  const problems = [];
  if (webPreferences.contextIsolation === false) problems.push("contextIsolation disabled");
  if (webPreferences.nodeIntegration === true) problems.push("nodeIntegration enabled");
  if (webPreferences.sandbox === false) problems.push("sandbox disabled");
  if (webPreferences.webSecurity === false) problems.push("webSecurity disabled");
  if (url.startsWith("http:")) problems.push("insecure URL");
  if (!csp || !csp.includes("default-src")) problems.push("missing CSP");
  else if (/'unsafe-(inline|eval)'/.test(csp)) problems.push("unsafe CSP");
  return problems;
}
```

## Explanation
Comparing with `=== false` / `=== true` respects the defaults: an omitted setting is the safe one. The CSP check first requires a policy at all, then flags the two keywords that re-enable injected scripts.

## Hints
1. Destructure with defaults: `{ webPreferences = {}, url = "", csp }`.
2. Use strict comparisons so missing values mean "default".
3. Check `csp.includes("default-src")` before looking for `'unsafe-inline'`/`'unsafe-eval'`.

## Tests
```test name="Safe and unsafe configurations"
@@append
console.log(JSON.stringify(audit({ url: "file:///app/index.html", csp: "default-src 'self'" })));
console.log(JSON.stringify(audit({ webPreferences: { nodeIntegration: true, contextIsolation: false, sandbox: false }, url: "http://example.com" })));
console.log(JSON.stringify(audit({ webPreferences: { webSecurity: false }, url: "https://app.example", csp: "default-src 'self' 'unsafe-inline'" })));
@@expect
[]
["contextIsolation disabled","nodeIntegration enabled","sandbox disabled","insecure URL","missing CSP"]
["webSecurity disabled","unsafe CSP"]
```
