---
id: py2-ex-anagrams
title: Gruppi di anagrammi
---
## Description
Leggi le parole dallo standard input (convertile in minuscolo; ignora le ripetizioni). Stampa ogni gruppo di **anagrammi** con almeno due parole diverse — parole con le stesse lettere in ordine diverso — un gruppo per riga, con le parole in ordine alfabetico separate da spazi. Ordina i gruppi per dimensione (dal più grande), poi per la loro prima parola.

Infine stampa la lettera più comune in tutte le parole in input (ripetizioni comprese) come `most common letter: e (5)`; in caso di parità, scegli la lettera che viene prima in ordine alfabetico.

## Objective
Raggruppare con defaultdict e contare con Counter.

## Explanation
Due parole sono anagrammi esattamente quando le loro lettere ordinate sono uguali, quindi `"".join(sorted(word))` è una chiave di raggruppamento perfetta. Un `defaultdict(set)` crea ogni gruppo al primo uso e ignora le parole ripetute. `Counter` conta le lettere; prendere il minimo di `(-count, letter)` sceglie il conteggio più alto e risolve le parità in ordine alfabetico.

## Hints
1. Chiave di ogni parola: `"".join(sorted(word))`.
2. `groups = defaultdict(set)` poi `groups[key].add(word)`; tieni i gruppi con `len(group) > 1`.
3. Ordina i gruppi con `key=lambda g: (-len(g), g[0])`; per la lettera usa `min(counts.items(), key=lambda kv: (-kv[1], kv[0]))`.

## Test names
- Gruppi e lettere
- Parità e ripetizioni
