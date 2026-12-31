---
id: fun-ex-countdown
title: Sistema il conto alla rovescia
---
## Description
Il programma dovrebbe leggere un numero `n` e stampare `n, n-1, …, 1`, uno per riga, seguiti da `Liftoff!`. Così com'è non finisce mai (i test lo fermano al limite di tempo). Scopri perché e correggilo.

## Objective
Assicurarsi che un ciclo avanzi verso la sua condizione di terminazione.

## Explanation
La condizione `n > 0` diventa falsa solo se `n` cambia dentro il ciclo. Decrementare `n` a ogni iterazione dà al ciclo l'avanzamento di cui ha bisogno.

## Hints
1. Traccia il ciclo: `n` cambia mai?
2. Ogni iterazione deve portare `n` più vicino a 0.
3. Aggiungi `n = n - 1` nel corpo del ciclo, dopo la print.

## Test names
- Da 3
- Da 1
