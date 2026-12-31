---
id: sb-ex-validation
title: Validazione basata sulle annotazioni
---
## Description
Completa `Validator.validate(Record object)` in modo che controlli le annotazioni di vincolo sui componenti del record e restituisca una `TreeMap` dal nome del componente al messaggio (vuota quando è valido):

| Annotazione | Regola | Messaggio |
|------------|------|---------|
| `@NotBlank` | non null e non vuoto | `must not be blank` |
| `@Size(max = N)` | lunghezza della stringa ≤ N | `size must be at most N` |
| `@Min(N)` | numero ≥ N | `must be at least N` |
| `@Email` | contiene esattamente una `@` con del testo prima e un punto dopo | `must be a valid email` |

Riporta solo il **primo** vincolo violato per ogni componente, nell'ordine della tabella. Lo standard input contiene righe `name,email,age`; `main` stampa il risultato per ciascuna.

## Objective
Leggere le annotazioni tramite reflection per validare i dati, come fa Bean Validation.

## Explanation
`getRecordComponents()` elenca i componenti con le loro annotazioni; il metodo accessor legge ogni valore. Una catena `if/else if` applica le regole in ordine di priorità, così viene riportato solo il primo fallimento per campo, e la `TreeMap` mantiene l'output ordinato per nome del campo.

## Hints
1. Cicla su `object.getClass().getRecordComponents()` e leggi i valori con `c.getAccessor().invoke(object)`.
2. Usa `isAnnotationPresent` / `getAnnotation` per leggere i vincoli e i loro parametri.
3. Una catena `else if` riporta solo la prima regola violata per componente.

## Test names
- Utenti validi e non validi
