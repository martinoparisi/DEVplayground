---
id: lx-ex-organize
title: Prepara l'albero di un progetto
---
## Description
Scrivi uno script che costruisca questa struttura nella directory corrente, con i contenuti indicati:

```text
shop/
├── README.md        "# Shop"
├── src/
│   └── app.py       "print('shop')"
└── config/
    └── app.conf     "port=8080"
```

Poi crea una copia di `config/app.conf` chiamata `config/app.conf.bak`, e infine sposta `README.md` in una nuova cartella `shop/docs`.

## Objective
Creare directory e file, copiare e spostare con i comandi fondamentali.

## Explanation
`mkdir -p` crea directory annidate in un colpo solo. La redirezione scrive i file, `cp` duplica la configurazione e `mv` sposta il README in `docs`.

## Hints
1. `mkdir -p shop/src shop/config shop/docs`.
2. `echo "..." > percorso` scrive ogni file.
3. `cp` la configurazione, poi `mv shop/README.md shop/docs/`.

## Test names
- Struttura
- Contenuti
