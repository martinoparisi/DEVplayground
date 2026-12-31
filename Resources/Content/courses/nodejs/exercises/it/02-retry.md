---
id: node-ex-retry
title: Riprovare con backoff
---
## Description
Scrivi `async function retry(task, attempts, delayMs)` che chiami la funzione async `task()` finché non riesce, al massimo `attempts` volte. Dopo ogni fallimento aspetta `delayMs * 2 ** (n - 1)` millisecondi (n = numero di fallimenti finora) prima di riprovare. Restituisci il risultato riuscito, oppure lancia l'**ultimo** errore quando falliscono tutti i tentativi.

I test chiamano `retry` dopo il tuo codice.

## Objective
Combinare async/await, try/catch e timer.

## Explanation
`return await task()` dentro il `try` è essenziale: senza `await`, una promise rifiutata sfuggirebbe al `catch`. Il ritardo raddoppia dopo ogni fallimento (backoff esponenziale), e non c'è un'attesa inutile dopo l'ultimo tentativo.

## Hints
1. Cicla `for (let n = 1; n <= attempts; n++)` con `try { return await task(); }`.
2. Ricorda l'errore nel `catch` e aspetta con una promise attorno a `setTimeout`.
3. Dopo il ciclo, `throw lastError`.

## Test names
- Riesce al terzo tentativo
- Si arrende con l'ultimo errore
