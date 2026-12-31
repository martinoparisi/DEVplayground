---
id: fun-ex-debug-total
title: Il totale è sbagliato
---
## Description
Il programma legge dei prezzi (uno per riga, terminati da una riga `end`) e dovrebbe stampare il totale con due decimali. Gira senza errori ma il risultato è sbagliato. Usa le print di debug o una tabella di traccia per trovare l'errore logico, poi correggilo.

Per `2.50`, `3.00`, `end` l'output deve essere `5.50`.

## Objective
Trovare un errore logico silenzioso osservando lo stato.

## Explanation
`total = price` sostituisce il totale accumulato con l'ultimo prezzo invece di sommarlo, così sopravvive solo l'ultimo prezzo. Un accumulatore deve combinare il valore precedente con quello nuovo.

## Hints
1. Aggiungi `print("debug", price, total)` dentro il ciclo ed eseguilo. Cosa succede a `total` ogni volta?
2. Un accumulatore deve usare il suo valore *precedente* quando si aggiorna.
3. Cambia `total = price` in `total = total + price` (oppure `total += price`).

## Test names
- Due prezzi
- Diversi prezzi
- Nessun prezzo
