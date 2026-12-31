---
id: ng-ex-validators
title: Validatori dei form
---
## Description
Scrivi funzioni di validazione in stile Angular (ognuna restituisce `null` quando il valore è valido):

- `required` → `{ required: true }` per `null`, `undefined` o stringhe vuote;
- `pattern(regex)` → `{ pattern: { requiredPattern: regex.source } }` quando un valore non vuoto non corrisponde (i valori vuoti sono validi: è compito di `required`);
- `range(min, max)` → `{ range: { min, max, actual } }` quando un numero è fuori da `[min, max]`;
- `validate(value, validators)` unisce tutti gli oggetti di errori in uno solo, oppure restituisce `null`.

## Objective
Scrivere piccole funzioni componibili con un tipo condiviso.

## Explanation
Ogni validatore controlla una regola e ignora i valori vuoti (tranne `required`), quindi si combinano liberamente. `validate` li esegue tutti e unisce gli oggetti di errori — esattamente come Angular riporta `control.errors`.

## Hints
1. Scrivi un helper `isEmpty(value)`.
2. `pattern` e `range` sono *fabbriche*: funzioni che restituiscono una `ValidatorFn`.
3. In `validate`, filtra i `null` e fai `Object.assign({}, ...errors)`.

## Test names
- Validatori singoli
- Combinati
