---
id: np-ex-grades
title: Filtrare con le maschere
---
## Description
`scores` è un array 2-D: una riga per studente, una colonna per esame. Scrivi `analyse(names, scores)` che restituisca una tupla:

1. la lista dei nomi degli studenti che hanno **ogni** esame almeno a 60;
2. il numero di singoli voti d'esame sotto 60;
3. l'array dei voti con ogni valore sotto 60 portato a 60 (una **copia** — l'originale non deve cambiare).

## Objective
Usare confronti, `all(axis=…)`, maschere e copie.

## Explanation
`(scores >= 60).all(axis=1)` dà un booleano per studente (riga); usarlo come maschera sui nomi seleziona gli studenti promossi. Sommare una maschera booleana conta i `True`. Assegnare tramite una maschera su una copia lascia intatto l'originale.

## Hints
1. `(scores >= 60).all(axis=1)` controlla ogni esame di ogni riga.
2. `(scores < 60).sum()` conta i voti insufficienti.
3. Prima copia, poi `raised[raised < 60] = 60`.

## Test names
- Analisi
