---
id: sb-ex-container
title: Un mini container IoC
---
## Description
Completa `Container.getBean(Class<T> type)`:

- i bean sono **singleton**: a ogni chiamata viene restituita la stessa istanza;
- crea un bean chiamando il suo primo costruttore dichiarato, risolvendo ogni parametro con `getBean` (in modo ricorsivo);
- se il tipo di un parametro è un'**interface**, usa l'implementazione registrata con `bind(interfaceType, implementationType)`; un'interface senza binding lancia `IllegalStateException("No implementation for <SimpleName>")`.

`main` (già scritto) legge il nome di uno scenario dallo standard input.

## Objective
Implementare l'iniezione nel costruttore con la reflection.

## Explanation
Il container restituisce prima i singleton in cache, poi risolve le interface tramite i binding, e infine costruisce l'oggetto dopo aver ottenuto ricorsivamente ogni parametro del costruttore. È l'essenza di ciò che fa Spring all'avvio (più scansione, ambiti, proxy e callback del ciclo di vita).

## Hints
1. Restituisci l'istanza in cache se `singletons` contiene il tipo.
2. Per le interface, cerca in `bindings` e lancia `IllegalStateException` quando manca.
3. Risolvi ogni voce di `constructor.getParameterTypes()` con `getBean` prima di `newInstance`.

## Test names
- Binding delle interface
- Sostituire l'implementazione
- Singleton
- Binding mancante
