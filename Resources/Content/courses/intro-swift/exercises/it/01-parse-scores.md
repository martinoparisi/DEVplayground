---
id: swift-ex-parse-scores
title: Leggere i punteggi in sicurezza
---
## Description
Scrivi `func summary(_ inputs: [String]) -> String` che converta ogni stringa in un `Int`, **ignorando** quelle che non sono interi, e restituisca:

- `"no valid scores"` se nessuna è valida;
- altrimenti `"count C, best B, average A"` dove la media ha un decimale.

Non usare `!` (spacchettamento forzato).

## Objective
Gestire gli optional senza andare in crash.

## Explanation
`compactMap` trasforma i risultati `Int?` in una lista di interi validi. `scores.max()` è un optional (un array vuoto non ha massimo), quindi `guard let` gestisce il caso vuoto e spacchetta il valore.

## Hints
1. `inputs.compactMap { Int($0) }` tiene solo i numeri validi.
2. `scores.max()` restituisce un optional — spacchettalo con `guard let`.
3. Formatta la media con `String(format: "%.1f", value)` — viene da `import Foundation`.

## Test names
- Input misto
- Niente di valido
