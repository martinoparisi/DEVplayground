---
id: cpp-ex-bank-account
title: Un conto bancario sicuro
---
## Description
Completa la classe `Account`:

- Il costruttore riceve il nome del titolare e un saldo iniziale in centesimi; un saldo iniziale negativo lancia `std::invalid_argument`.
- `deposit(cents)` aggiunge denaro; gli importi ≤ 0 lanciano `std::invalid_argument`.
- `withdraw(cents)` restituisce `false` (e non cambia nulla) quando il saldo è insufficiente, altrimenti sottrae e restituisce `true`.
- `balance()` e `owner()` sono getter `const`.

I test aggiungono il proprio `main` sotto la tua classe.

## Objective
Proteggere un'invariante (il saldo non è mai negativo) con dati privati, validazione e metodi const.

## Explanation
Tutti i controlli stanno dentro la classe, quindi nessuno che la chiama può mettere un `Account` in uno stato non valido. Lanciare un'eccezione dal costruttore significa che un conto non valido non esiste mai.

## Hints
1. Valida nel corpo del costruttore e `throw std::invalid_argument("...")`.
2. `withdraw` deve confrontare con `balance_` prima di cambiare qualsiasi cosa.
3. Rifiuta anche gli importi non positivi.

## Test names
- Deposito e prelievo
- Fondi insufficienti
- Gli importi non validi lanciano un'eccezione
