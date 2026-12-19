---
id: js2-ex-emitter
title: Un emettitore di eventi
---
## Description
Scrivi una piccola classe `Emitter`:

- `on(event, listener)` registra un listener e restituisce una funzione che lo rimuove;
- `once(event, listener)` registra un listener che viene eseguito solo per il prossimo emit;
- `emit(event, ...args)` chiama i listener di quell'evento **nell'ordine di registrazione**, passando gli argomenti, con `this` impostato all'emettitore (per le funzioni normali), e restituisce quanti listener sono stati eseguiti.

## Objective
Gestire i listener e controllare che cosa sia `this` dentro le callback.

## Explanation
La closure restituita ricorda quale listener rimuovere, così chi chiama non ha mai bisogno di un handle o di un id. `emit` scorre una copia, quindi un listener `once` che si rimuove da solo non disturba il ciclo. `listener.apply(this, args)` imposta `this` all'emettitore — dentro `once`, il wrapper è apposta una `function` normale, così riceve quel `this` e lo inoltra.

## Hints
1. Tieni una `Map` dal nome dell'evento a un array di listener.
2. `on` restituisce `() => { ... splice ... }`; `once` avvolge il listener in una funzione che chiama prima quella di rimozione.
3. In `emit`, scorri una copia dell'array e chiama `listener.apply(this, args)`.

## Test names
- on, once, off
- this e argomenti
- Ordine e indipendenza
