---
id: cpp-ex-bank-account
title: A safe bank account
kind: complete
difficulty: intermediate
runtime: cpp
lesson: cpp-classes
skills: cpp-classes
---
## Description
Complete the `Account` class:

- The constructor takes the owner's name and an initial balance in cents; a negative initial balance throws `std::invalid_argument`.
- `deposit(cents)` adds money; amounts ≤ 0 throw `std::invalid_argument`.
- `withdraw(cents)` returns `false` (and changes nothing) when the balance is insufficient, otherwise subtracts and returns `true`.
- `balance()` and `owner()` are `const` getters.

The tests add their own `main` below your class.

## Objective
Protect an invariant (balance never negative) with private data, validation and const methods.

## Starter
```cpp
#include <stdexcept>
#include <string>

class Account {
public:
    Account(std::string owner, long cents) : owner_(owner), balance_(cents) {}
    void deposit(long cents) { balance_ += cents; }
    bool withdraw(long cents) { balance_ -= cents; return true; }
    long balance() const { return balance_; }
    const std::string& owner() const { return owner_; }

private:
    std::string owner_;
    long balance_;
};
```

## Solution
```cpp
#include <stdexcept>
#include <string>
#include <utility>

class Account {
public:
    Account(std::string owner, long cents) : owner_(std::move(owner)), balance_(cents) {
        if (cents < 0) throw std::invalid_argument("negative initial balance");
    }
    void deposit(long cents) {
        if (cents <= 0) throw std::invalid_argument("deposit must be positive");
        balance_ += cents;
    }
    bool withdraw(long cents) {
        if (cents <= 0 || cents > balance_) return false;
        balance_ -= cents;
        return true;
    }
    long balance() const { return balance_; }
    const std::string& owner() const { return owner_; }

private:
    std::string owner_;
    long balance_;
};
```

## Explanation
All checks live inside the class, so no caller can put an `Account` into an invalid state. Throwing from the constructor means an invalid account never exists at all.

## Hints
1. Validate in the constructor body and `throw std::invalid_argument("...")`.
2. `withdraw` should compare against `balance_` before changing anything.
3. Reject non-positive amounts too.

## Tests
```test name="Deposit and withdraw"
@@append
#include <iostream>
int main() {
    Account a("Ada", 1000);
    a.deposit(500);
    std::cout << a.withdraw(300) << ' ' << a.balance() << '\n';
}
@@expect
1 1200
```
```test name="Insufficient funds"
@@append
#include <iostream>
int main() {
    Account a("Ada", 100);
    std::cout << a.withdraw(150) << ' ' << a.balance() << '\n';
}
@@expect
0 100
```
```test name="Invalid amounts throw"
@@append
#include <iostream>
int main() {
    int errors = 0;
    try { Account bad("X", -1); } catch (const std::invalid_argument&) { errors++; }
    Account a("Y", 0);
    try { a.deposit(0); } catch (const std::invalid_argument&) { errors++; }
    std::cout << errors << ' ' << a.balance() << '\n';
}
@@expect
2 0
```
