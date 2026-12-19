---
id: py2-ex-describe
title: Parametri flessibili
---
## Description
Scrivi due funzioni:

- `describe(name, *tags, sep=", ", **details)` restituisce `name`, poi — se ci sono tag — uno spazio e i tag tra parentesi quadre uniti con `sep`, poi ` chiave=valore` per ogni dettaglio, in ordine di chiave. `describe("Tea", "hot", "drink", sep="/", price=2.5)` → `Tea [hot/drink] price=2.5`.
- `remember(item, seen=None)` aggiunge `item` a `seen` (una nuova lista quando non viene passata) e la restituisce. Il codice di partenza ha il classico bug del default modificabile: correggilo.

## Objective
Usare *args, **kwargs, parametri solo con nome e default sicuri.

## Explanation
`tags` è una tupla degli argomenti posizionali in più e `details` un dizionario degli argomenti con nome in più; `sep` viene dopo `*tags`, quindi si può passare solo per nome. In `remember`, `None` indica «nessuna lista passata» e a ogni chiamata viene creata una lista nuova invece di condividere un'unica lista predefinita.

## Hints
1. `sep.join(tags)` unisce i tag; aggiungi le parentesi solo quando `tags` non è vuoto.
2. Cicla su `sorted(details)` per avere le chiavi in ordine.
3. `def remember(item, seen=None):` poi `if seen is None: seen = []`.

## Test names
- describe
- Nessun default condiviso
- sep è solo con nome
