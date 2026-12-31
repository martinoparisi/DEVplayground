---
id: ng-ex-injector
title: Costruire un injector
---
## Description
Implementa `Injector.get(token)`:

- i provider sono `{ provide, useClass?, useValue?, deps? }`;
- `useValue` restituisce quel valore; altrimenti costruisci `useClass` (o il token stesso) passando i `deps` risolti in ordine;
- ogni token viene creato **una sola volta** per injector (singleton);
- un provider mancante lancia `Error("No provider for <Name>")`;
- un ciclo di dipendenze lancia `Error("Circular dependency: A -> B -> A")` (i nomi dei token in ordine di risoluzione).

## Objective
Capire come la DI risolve i grafi delle dipendenze.

## Explanation
Una cache rende ogni token un singleton all'interno dell'injector. Una pila dei token in corso di risoluzione rileva i cicli: se un token ricompare prima di essere terminato, la parte della pila dalla sua prima occorrenza è il ciclo. `finally` mantiene corretta la pila anche quando viene lanciato un errore.

## Hints
1. Tieni una `Map` delle istanze create e restituisci prima quelle in cache.
2. Risolvi ricorsivamente i `deps` con `this.get(dep)` prima di chiamare `new`.
3. Tieni traccia dei token in risoluzione in un array per segnalare i cicli.

## Test names
- Singleton e sostituzione
- Errori
