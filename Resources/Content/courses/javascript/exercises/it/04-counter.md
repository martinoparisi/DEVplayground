---
id: js-ex-counter
title: Un contatore con stato privato
---
## Description
Scrivi `createCounter(start = 0)` che restituisca un oggetto con tre metodi:

- `increment()` aggiunge 1 e restituisce il nuovo valore,
- `decrement()` sottrae 1 e restituisce il nuovo valore,
- `reset()` torna a `start` e lo restituisce.

Il valore attuale **non** deve essere una proprietà dell'oggetto restituito: tienilo in una closure.

## Objective
Usare una closure per mantenere uno stato privato.

## Explanation
`value` vive nell'ambito di ogni chiamata a `createCounter`. Le tre arrow function si chiudono su di lui, quindi lo condividono mentre il codice esterno non può raggiungerlo.

## Hints
1. Dichiara `let value = start;` dentro `createCounter`.
2. Restituisci un oggetto letterale le cui proprietà sono funzioni che cambiano `value`.
3. `++value` incrementa e vale il nuovo valore.

## Test names
- Conteggio
- Partenza e reset
- Indipendenti e privati
