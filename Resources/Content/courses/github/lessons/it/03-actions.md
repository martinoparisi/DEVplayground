## Automazione nel repository

**GitHub Actions** esegue dei **workflow** — file YAML in `.github/workflows/` — sulle macchine di GitHub quando avvengono degli eventi: un push, una pull request, una pianificazione, un avvio manuale. L'uso più comune è l'**integrazione continua** (CI): ogni push e ogni PR vengono compilati e testati automaticamente, e il risultato compare come controllo sulla PR.

```yaml
# .github/workflows/ci.yml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm
      - run: npm ci
      - run: npm test
```

Premi **Provalo**: il verificatore integrato analizza lo YAML e ne mostra la struttura (gli errori di indentazione vengono segnalati con la loro riga).

## L'anatomia

- `on`: gli eventi che lo avviano (con filtri come `branches`, `paths`, `tags`).
- `jobs`: girano in parallelo per default; `needs: [build]` crea delle dipendenze.
- `runs-on`: l'immagine della macchina (`ubuntu-latest`, `macos-latest`, `windows-latest`).
- `steps`: o `uses:` (un'**action** riutilizzabile, con versione fissata) o `run:` (comandi di shell).
- `with:` passa input a un'action; `env:` imposta variabili d'ambiente.

## Matrici e segreti

Una **matrice** esegue lo stesso job per più configurazioni; i **segreti** (impostati nelle impostazioni del repository) vengono iniettati senza mai comparire nei log:

```yaml
name: Test matrix
on: [push]
jobs:
  test:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [ubuntu-latest, macos-latest]
        python: ["3.12", "3.13"]
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: ${{ matrix.python }}
      - run: pip install -r requirements.txt && pytest
  deploy:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
      - run: ./deploy.sh
        env:
          API_TOKEN: ${{ secrets.API_TOKEN }}
```

Questo crea quattro job di test (2 sistemi operativi × 2 versioni di Python) e un job di deploy che viene eseguito solo su `main` dopo che tutti i test sono passati.

> [!WARNING] Sicurezza dei workflow
> Fissa le action di terze parti a una versione (o a uno SHA di commit), dai ai workflow i `permissions` minimi e fai attenzione a `pull_request_target` — il codice proveniente dai fork non deve mai vedere i tuoi segreti.

```quiz id=gh-act-q1 type=single skill=gh-actions
? Dove si trovano i file dei workflow?
+ `.github/workflows/*.yml`
- `actions/*.json`
- `.git/hooks/`
- `workflows.yml` nella radice del repository
> GitHub trova i workflow solo in .github/workflows.
```

```quiz id=gh-act-q2 type=single skill=gh-actions
? Una matrice ha `node: [20, 22, 24]` e `os: [ubuntu-latest, windows-latest]`. Quanti job vengono eseguiti?
+ 6
- 5
- 3
- 2
> Ogni combinazione: 3 × 2.
```

```exercise
gh-ex-actions
```

> [!SUMMARY]
> - I workflow in `.github/workflows/` reagiscono agli eventi (`on:`) ed eseguono job fatti di step.
> - Gli step usano action con versione (`uses:`) o comandi (`run:`); `needs`/`if` controllano ordine e condizioni.
> - Le matrici moltiplicano le configurazioni; i segreti restano fuori dal codice e dai log.
