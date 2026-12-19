---
id: bash-ex-organize
title: Organizza i file per estensione
---
## Description
I test creano una cartella `inbox` con alcuni file. Scrivi una funzione `organize DIR` che sposti ogni file normale che si trova direttamente dentro `DIR` in una sottocartella chiamata come la sua estensione (`report.pdf` → `DIR/pdf/report.pdf`). I file senza estensione vanno in `DIR/other`. Poi stampa una riga per sottocartella, in ordine, come `ext: N`.

## Objective
Scorrere i file in sicurezza (i nomi possono contenere spazi), usare l'espansione dei parametri e `mkdir -p`.

## Explanation
Il glob `"$dir"/*` gestisce in sicurezza i nomi con spazi (a differenza di analizzare l'output di `ls`). `${name##*.}` tiene ciò che segue l'ultimo punto. I glob si espandono in ordine, quindi il riepilogo è già alfabetico.

## Hints
1. Cicla con `for file in "$dir"/*` e salta ciò che non è un file con `[ -f "$file" ] || continue`.
2. `${file##*/}` è il nome del file, `${name##*.}` la sua estensione; verifica `[[ "$name" == *.* ]]`.
3. `mkdir -p` poi `mv`; infine conta i file in ogni sottocartella.

## Test names
- File misti
