---
id: bash-ex-word-stats
title: La parola più frequente
---
## Description
Il tuo script riceve del testo sullo standard input. Stampa:

1. il numero di righe,
2. la parola più frequente (in minuscolo) e il suo conteggio, come `parola conteggio`.

Le parole sono separate da spazi. In caso di parità, stampa quella che viene prima in ordine alfabetico.

## Objective
Combinare gli strumenti standard con le pipe.

## Explanation
`cat` cattura lo stdin così da poterlo analizzare due volte. `tr` converte in minuscolo e mette una parola per riga; `sort | uniq -c` conta; ordinare per conteggio decrescente e poi per parola crescente rende deterministici i pareggi; `awk` scambia le colonne.

## Hints
1. Salva lo stdin in una variabile: `text=$(cat)`, poi passalo in una pipe con `printf '%s\n' "$text" | …`.
2. Una parola per riga: `tr -s ' ' '\n'`; minuscolo: `tr 'A-Z' 'a-z'`.
3. Conta con `sort | uniq -c`, ordina con `sort -k1,1nr -k2,2`, tieni la prima con `head -n 1`.

## Test names
- Due righe
- Parità risolta in ordine alfabetico
