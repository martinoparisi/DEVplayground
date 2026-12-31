---
id: sui-ex-builder
title: Il tuo result builder
---
## Description
Completa il `@resultBuilder` chiamato `HTMLBuilder` in modo che la funzione `div` dei test possa contenere stringhe, `if` (con e senza `else`) e cicli `for` — esattamente le funzionalità supportate da `@ViewBuilder`. Ogni elemento è una `String`; il builder le raccoglie in `[String]`.

Ti servono `buildBlock`, `buildExpression`, `buildOptional`, `buildEither(first:)`, `buildEither(second:)` e `buildArray`.

## Objective
Capire come il `@ViewBuilder` di SwiftUI trasforma le istruzioni in valori.

## Explanation
`buildExpression` avvolge ogni stringa in un array così ogni istruzione ha lo stesso tipo; `buildBlock` li concatena. Un `if` senza `else` diventa `buildOptional`, `if/else` diventa `buildEither`, e un ciclo `for` produce un array per iterazione che `buildArray` appiattisce.

## Hints
1. Rendi ogni risultato parziale un `[String]`; `buildExpression` converte una singola `String`.
2. `buildBlock(_ parts: [String]...)` appiattisce.
3. Aggiungi `buildOptional`, entrambi i metodi `buildEither` e `buildArray`.

## Test names
- Istruzioni, condizioni e cicli
