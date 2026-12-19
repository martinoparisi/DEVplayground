---
id: js2-ex-bank
title: A bank account class
kind: write
difficulty: intermediate
runtime: node
lesson: js2-classes
skills: js2-classes
---
## Description
Implement `BankAccount` and `SavingsAccount`:

- `new BankAccount(owner)` starts at balance 0; the balance is a **private** field exposed through a read-only `balance` getter;
- `deposit(amount)` and `withdraw(amount)` accept positive numbers only (otherwise `RangeError("amount must be positive")`) and return `this` so calls can be chained;
- withdrawing more than the balance throws `InsufficientFundsError` (a subclass of `Error` with `name` `"InsufficientFundsError"` and a `missing` property with the missing amount);
- `history` returns a copy of the operations as strings: `["deposit 100", "withdraw 30"]`;
- `static transfer(from, to, amount)` withdraws then deposits;
- `SavingsAccount extends BankAccount` adds `addInterest(rate)`, which deposits `Math.round(balance * rate)`.

## Objective
Use private fields, getters, static methods, inheritance and custom errors.

## Checks
- require `#` Store the balance in a private `#` field.

## Starter
```javascript
class InsufficientFundsError extends Error {}

class BankAccount {
  constructor(owner) {
    this.owner = owner;
    this.balance = 0;
  }
}

class SavingsAccount extends BankAccount {}
```

## Solution
```javascript
class InsufficientFundsError extends Error {
  constructor(missing) {
    super(`insufficient funds: missing ${missing}`);
    this.name = "InsufficientFundsError";
    this.missing = missing;
  }
}

class BankAccount {
  #balance = 0;
  #history = [];

  constructor(owner) {
    this.owner = owner;
  }

  get balance() {
    return this.#balance;
  }

  get history() {
    return [...this.#history];
  }

  #check(amount) {
    if (typeof amount !== "number" || !(amount > 0)) throw new RangeError("amount must be positive");
  }

  deposit(amount) {
    this.#check(amount);
    this.#balance += amount;
    this.#history.push(`deposit ${amount}`);
    return this;
  }

  withdraw(amount) {
    this.#check(amount);
    if (amount > this.#balance) throw new InsufficientFundsError(amount - this.#balance);
    this.#balance -= amount;
    this.#history.push(`withdraw ${amount}`);
    return this;
  }

  static transfer(from, to, amount) {
    from.withdraw(amount);
    to.deposit(amount);
  }
}

class SavingsAccount extends BankAccount {
  addInterest(rate) {
    return this.deposit(Math.round(this.balance * rate));
  }
}
```

## Explanation
The `#balance` field can only change through `deposit` and `withdraw`, which validate every amount — no outside code can break the invariant. The getter makes `balance` readable but not assignable, and `history` returns a copy so callers can't rewrite the past. `transfer` withdraws first: if that throws, nothing is deposited.

## Hints
1. `#balance = 0;` and `get balance() { return this.#balance; }`.
2. A private helper `#check(amount)` keeps the validation in one place; return `this` from `deposit`/`withdraw`.
3. `InsufficientFundsError` calls `super(message)`, then sets `this.name` and `this.missing`.

## Tests
```test name="Deposits, withdrawals, history"
@@append
const acc = new BankAccount("Ada");
acc.deposit(100).withdraw(30).deposit(5);
console.log(acc.balance, acc.history, Object.keys(acc));
acc.history.push("hack");
console.log(acc.history.length);
@@expect
75 [ 'deposit 100', 'withdraw 30', 'deposit 5' ] [ 'owner' ]
3
```
```test name="Errors"
@@append
const acc = new BankAccount("Bob").deposit(50);
for (const action of [() => acc.withdraw(80), () => acc.deposit(-5), () => acc.deposit("10")]) {
  try {
    action();
  } catch (err) {
    console.log(err.name, err.message, err.missing ?? "-", err instanceof Error);
  }
}
console.log(acc.balance);
@@expect
InsufficientFundsError insufficient funds: missing 30 30 true
RangeError amount must be positive - true
RangeError amount must be positive - true
50
```
```test name="Transfer and savings" hidden
@@append
const a = new BankAccount("A").deposit(200);
const s = new SavingsAccount("S").deposit(1000);
BankAccount.transfer(a, s, 50);
s.addInterest(0.025);
console.log(a.balance, s.balance, s instanceof BankAccount, s.history.at(-1));
try {
  BankAccount.transfer(a, s, 500);
} catch (err) {
  console.log(err.name, a.balance, s.balance);
}
@@expect
150 1076 true deposit 26
InsufficientFundsError 150 1076
```
