---
id: go-ex-word-frequency
title: Le parole più frequenti
---
## Description
Scrivi `func TopWords(text string, n int) []string` che restituisca le `n` parole più frequenti di `text` (in minuscolo, divise sugli spazi), dalla più frequente. Le parità vengono risolte in ordine alfabetico. Se ci sono meno di `n` parole distinte, restituiscile tutte.

## Objective
Contare con una map, poi ordinare una slice di chiavi con `sort.Slice`.

## Explanation
La map conta le occorrenze; le sue chiavi vanno in una slice perché le map non si possono ordinare. Il confronto di `sort.Slice` ordina prima per conteggio e alfabeticamente a parità di conteggio, quindi il risultato è deterministico.

## Hints
1. `strings.Fields(strings.ToLower(text))` divide e normalizza.
2. Raccogli le chiavi della map in una slice, poi `sort.Slice` con un confronto a due livelli.
3. Tronca con `words[:n]` solo se `len(words) > n`.

## Test names
- Frequenze
- Meno parole di n
