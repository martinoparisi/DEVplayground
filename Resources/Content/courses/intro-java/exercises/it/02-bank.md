---
id: java-ex-bank
title: Comandi di un conto bancario
---
## Description
Completa la classe `Account` in modo che il programma elabori i comandi dallo standard input:

- `deposit N` aggiunge N centesimi (N deve essere > 0, altrimenti stampa `invalid amount`);
- `withdraw N` toglie N centesimi, oppure stampa `insufficient funds` e non cambia nulla;
- `balance` stampa il saldo come `balance 12.34`.

`main` è già scritto. Non rendere pubblico `balanceCents`: ogni modifica deve passare dai metodi.

## Objective
Incapsulare lo stato e far rispettare le regole dentro la classe.

## Explanation
I metodi restituiscono `false` invece di modificare il saldo quando una regola verrebbe violata, così l'oggetto non può mai arrivare in uno stato non valido. Memorizzare i centesimi in un `long` evita i problemi di arrotondamento della virgola mobile con i soldi.

## Hints
1. Rifiuta i depositi non positivi restituendo `false`.
2. In `withdraw`, confronta con `balanceCents` prima di sottrarre.
3. Formatta con `String.format("balance %d.%02d", cents / 100, cents % 100)`.

## Test names
- Sessione
- Conto vuoto
