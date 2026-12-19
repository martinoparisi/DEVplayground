---
id: bash-ex-log-report
title: Report dei log
---
## Description
Lo standard input contiene righe di log come `2026-11-22 10:15:02 ERROR disk full`. Stampa:

1. `errors N` — il numero di righe il cui livello (terzo campo) è `ERROR`;
2. i livelli con i loro conteggi, dal più frequente (parità in ordine alfabetico), come `LIVELLO conteggio`.

## Objective
Combinare awk, sort e uniq in una pipeline.

## Explanation
Leggere lo stdin una volta in una variabile permette allo script di riusarlo due volte. `awk '$3 == "ERROR"'` stampa le righe corrispondenti; `wc -l` le conta. La pipeline delle frequenze ordina per conteggio (numerico, al contrario) e poi per nome (`-k2,2`), e un `awk` finale scambia le colonne.

## Hints
1. `input=$(cat)` memorizza tutto lo stdin.
2. `awk '{ print $3 }'` estrae la colonna del livello.
3. `sort | uniq -c | sort -k1,1nr -k2,2` ordina per conteggio e poi per nome.

## Test names
- Livelli misti
- Nessun errore
