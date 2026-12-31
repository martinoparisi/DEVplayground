---
id: js-ex-fix-equality
title: Sistema il confronto approssimativo
---
## Description
`isAnswer(value)` dovrebbe restituire `true` solo per il **numero** `42` — non per la stringa `"42"`, non per `"042"` e non per `[42]`. Al momento usa l'uguaglianza non stretta e li accetta tutti. Correggila.

## Objective
Usare l'uguaglianza stretta per evitare bug da conversione di tipo.

## Explanation
`==` converte entrambi i lati in un tipo comune: `"42"`, `"042"` e `[42]` diventano tutti il numero 42. `===` richiede lo stesso tipo, quindi passa solo il numero.

## Hints
1. Prova `console.log("42" == 42, [42] == 42)` nel pannello Esegui.
2. Quale operatore confronta senza convertire i tipi?
3. Sostituisci `==` con `===`.

## Test names
- Il numero 42
- I sosia vengono rifiutati
