---
id: py-ex-safe-sum
title: Somma quel che puoi
---
## Description
Il programma legge valori separati da virgole e stampa la somma dei **numeri interi** tra di essi, più quanti valori sono stati saltati. Va in crash con input come `4, x, 10, 2.5, -3`.

Eseguilo, leggi il traceback e rendilo robusto: i valori non validi (come `x` o `2.5`) devono essere saltati e contati, senza mandare in crash il programma.

```text
sum 11
skipped 2
```

## Objective
Usare il traceback per localizzare un errore, poi gestire l'eccezione specifica.

## Explanation
Il traceback termina con `ValueError: invalid literal for int() with base 10: ' x'`, e indica la riga `int(part)`. Racchiudere solo quella conversione in `try`/`except ValueError` salta i valori sbagliati mentre il ciclo continua. `int()` ignora già gli spazi attorno.

## Hints
1. Eseguilo con l'input che fallisce e leggi l'**ultima** riga del traceback. Quale riga e quale eccezione?
2. Racchiudi solo la conversione rischiosa in un `try:` e cattura quel tipo di eccezione specifico.
3. Nel blocco `except ValueError:`, aggiungi 1 a `skipped`.

## Test names
- Valori misti
- Tutti validi
- Nessuno valido
