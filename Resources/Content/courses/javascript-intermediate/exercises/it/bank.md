---
id: js2-ex-bank
title: Una classe per il conto bancario
---
## Description
Implementa `BankAccount` e `SavingsAccount`:

- `new BankAccount(owner)` parte con saldo 0; il saldo è un campo **privato** esposto tramite un getter `balance` di sola lettura;
- `deposit(amount)` e `withdraw(amount)` accettano solo numeri positivi (altrimenti `RangeError("amount must be positive")`) e restituiscono `this` perché le chiamate si possano concatenare;
- prelevare più del saldo lancia `InsufficientFundsError` (una sottoclasse di `Error` con `name` `"InsufficientFundsError"` e una proprietà `missing` con l'importo mancante);
- `history` restituisce una copia delle operazioni come stringhe: `["deposit 100", "withdraw 30"]`;
- `static transfer(from, to, amount)` preleva e poi deposita;
- `SavingsAccount extends BankAccount` aggiunge `addInterest(rate)`, che deposita `Math.round(balance * rate)`.

## Objective
Usare campi privati, getter, metodi statici, ereditarietà ed errori personalizzati.

## Explanation
Il campo `#balance` può cambiare solo attraverso `deposit` e `withdraw`, che validano ogni importo — nessun codice esterno può violare l'invariante. Il getter rende `balance` leggibile ma non assegnabile, e `history` restituisce una copia così chi chiama non può riscrivere il passato. `transfer` preleva per primo: se questo lancia un errore, non viene depositato nulla.

## Hints
1. `#balance = 0;` e `get balance() { return this.#balance; }`.
2. Un helper privato `#check(amount)` tiene la validazione in un solo posto; restituisci `this` da `deposit`/`withdraw`.
3. `InsufficientFundsError` chiama `super(message)`, poi imposta `this.name` e `this.missing`.

## Test names
- Depositi, prelievi, storico
- Errori
- Trasferimento e risparmio
