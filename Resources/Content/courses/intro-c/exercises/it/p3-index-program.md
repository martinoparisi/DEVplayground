---
id: c-proj-index-3
title: "Indice di parole 3/3: il programma"
---
## Description
Scrivi `main` usando entrambe le strutture:

1. leggi lo standard input carattere per carattere; una parola è una sequenza di lettere ASCII, convertita in minuscolo (le parole più lunghe di 63 lettere vengono troncate);
2. conta ogni parola con la map; la prima volta che una parola compare, aggiungila anche a uno `StrVec`;
3. ordina il vettore con `qsort` per conteggio (dal più alto), parità in ordine alfabetico;
4. stampa le prime 5 come `parola conteggio`, poi `N distinct words`;
5. libera tutto.

## Objective
Combinare le tue strutture dati in un programma completo e senza leak.

## Explanation
La map risponde a «quante volte?», il vettore tiene l'elenco delle parole distinte da ordinare. Il comparatore di `qsort` non può ricevere argomenti in più, quindi legge i conteggi attraverso un puntatore a livello di file impostato subito prima dell'ordinamento.

## Hints
1. Accumula le lettere in un piccolo buffer e chiudi una parola a ogni carattere che non è una lettera (e a EOF).
2. `map_inc` restituisce 1 per una parola nuova: è allora che la aggiungi con `vec_push`.
3. Confronta prima i conteggi, poi `strcmp` — il comparatore riceve puntatori a `char *`.

## Test names
- Parole più frequenti
- Poche parole
