---
id: ng-ex-pipe
title: Una pipe per il tempo relativo
---
## Description
Implementa il metodo `transform(value: Date, now: Date): string` di `TimeAgoPipe` (in Angular, il template userebbe `{{ post.date | timeAgo }}`):

| Differenza | Output |
|------------|--------|
| sotto i 60 secondi | `just now` |
| sotto i 60 minuti | `N minute(s) ago` |
| sotto le 24 ore | `N hour(s) ago` |
| altrimenti | `N day(s) ago` |

Usa il singolare quando N vale 1 (`1 minute ago`). Le date nel futuro restituiscono `in the future`.

## Objective
Scrivere un metodo di classe puro e testabile come le pipe di Angular.

## Explanation
La differenza in secondi viene confrontata partendo dall'unità più grande. Poiché `transform` dipende solo dai suoi argomenti, è una pipe *pura*: Angular può tenerne in cache l'output finché gli input non cambiano.

## Hints
1. Calcola `seconds = Math.floor((now.getTime() - value.getTime()) / 1000)`.
2. Controlla le unità dalla più grande (giorno) alla più piccola (minuto).
3. Aggiungi `"s"` solo quando il numero non vale 1.

## Test names
- Intervalli
