---
id: py-ex-file-stats
title: Scrivi, poi rileggi un file
---
## Description
La prima riga di input è un numero `N`; le `N` righe successive sono testo. Il programma deve:

1. scrivere quelle `N` righe in un file chiamato `notes.txt`;
2. **riaprire** `notes.txt` e, leggendo dal file, stampare:

```text
lines: <numero di righe>
words: <numero di parole>
longest: <la riga più lunga>
```

Se più righe sono lunghe uguali, stampa la prima.

## Objective
Scrivere e leggere file in modo sicuro con `with open(...)`.

## Explanation
`write` non aggiunge il ritorno a capo, quindi ogni riga riceve `"\n"`. Rileggendo, ogni riga termina con `"\n"`, tolto da `rstrip`. Usare `>` (non `>=`) tiene la prima tra le righe lunghe uguali.

## Hints
1. Apri in modalità `"w"` per scrivere, e aggiungi tu `"\n"` dopo ogni riga.
2. Riapri in lettura e cicla sull'oggetto file riga per riga.
3. Togli il ritorno a capo da ogni riga prima di misurarla; `len(line.split())` conta le parole.

## Test names
- Tre righe
- Una riga
