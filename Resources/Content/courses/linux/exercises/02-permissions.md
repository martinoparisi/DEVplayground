---
id: lx-ex-permissions
title: Lock down files
kind: write
difficulty: beginner
runtime: bash
lesson: lx-permissions
skills: lx-permissions
---
## Description
The tests create `deploy.sh`, `secrets.env` and the directory `public`. Write a function `secure` that sets:

- `deploy.sh` → owner read/write/execute, group read/execute, others nothing (`rwxr-x---`);
- `secrets.env` → owner read/write only (`rw-------`);
- `public` → owner full access, everyone else may list and enter (`rwxr-xr-x`).

## Objective
Translate permission requirements into chmod.

## Starter
```bash
secure() {
    chmod 777 deploy.sh secrets.env public
}
```

## Solution
```bash
secure() {
    chmod 750 deploy.sh
    chmod 600 secrets.env
    chmod 755 public
}
```

## Explanation
Each digit is the sum of r (4), w (2) and x (1) for owner, group and others: 7 = rwx, 5 = r-x, 6 = rw-, 0 = none.

## Hints
1. rwx = 7, r-x = 5, rw- = 6, --- = 0.
2. `chmod 750 deploy.sh`, then the other two.
3. Directories need `x` to be entered.

## Tests
```test name="Permissions"
@@append
echo 'echo hi' > deploy.sh; echo 'TOKEN=x' > secrets.env; mkdir -p public
secure
for f in deploy.sh secrets.env public; do ls -ld "$f" | cut -c1-10; done
@@expect
-rwxr-x---
-rw-------
drwxr-xr-x
```
