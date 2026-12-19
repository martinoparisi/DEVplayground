---
id: py2-ex-leaderboard
title: Classifica con parità
---
## Description
Ogni riga di input contiene un nome e un punteggio intero (le righe vuote vengono ignorate). Stampa la classifica ordinata per punteggio (dal più alto) e, a parità di punteggio, per nome. I giocatori con lo stesso punteggio condividono la stessa posizione, e la posizione successiva salta di conseguenza (`1, 1, 3`). Formato: `1. Ada 92`.

## Objective
Ordinare con una chiave composta e numerare le righe con enumerate.

## Explanation
La chiave `(-score, name)` ordina i punteggi dal più alto al più basso e risolve le parità in ordine alfabetico in una sola passata. `enumerate(..., start=1)` dà a ogni riga la sua posizione; la posizione in classifica cambia solo quando cambia il punteggio, il che produce lo schema `1, 1, 3` usato nello sport.

## Hints
1. `sorted(entries, key=lambda e: (-e[1], e[0]))`.
2. Cicla con `for position, (name, score) in enumerate(ranked, start=1)`.
3. Tieni il punteggio precedente: quando cambia, la posizione in classifica diventa quella corrente.

## Test names
- Classifica con una parità
- Diverse parità
