---
id: swift-ex-tickets
title: Validated transfers
kind: write
difficulty: intermediate
runtime: swift
lesson: swift-errors
skills: swift-errors
---
## Description
Complete `transfer(_:from:to:)`, which moves money between two accounts (a dictionary name → balance):

- throw `TransferError.unknownAccount(name)` if either account doesn't exist (check `from` first);
- throw `TransferError.invalidAmount` if `amount <= 0`;
- throw `TransferError.insufficientFunds(available:)` if the source balance is too low;
- otherwise update both balances.

## Objective
Throw specific errors with `guard`, and leave the data unchanged when an error occurs.

## Starter
```swift
enum TransferError: Error, Equatable {
    case unknownAccount(String)
    case invalidAmount
    case insufficientFunds(available: Int)
}

func transfer(_ amount: Int, from: String, to: String, in accounts: inout [String: Int]) throws {
    accounts[from]! -= amount
    accounts[to]! += amount
}
```

## Solution
```swift
enum TransferError: Error, Equatable {
    case unknownAccount(String)
    case invalidAmount
    case insufficientFunds(available: Int)
}

func transfer(_ amount: Int, from: String, to: String, in accounts: inout [String: Int]) throws {
    guard let source = accounts[from] else { throw TransferError.unknownAccount(from) }
    guard accounts[to] != nil else { throw TransferError.unknownAccount(to) }
    guard amount > 0 else { throw TransferError.invalidAmount }
    guard source >= amount else { throw TransferError.insufficientFunds(available: source) }
    accounts[from] = source - amount
    accounts[to, default: 0] += amount
}
```

## Explanation
Every check happens before any change, so a thrown error leaves both balances untouched. `guard let` unwraps the source balance and exits early when it's missing.

## Hints
1. `guard let source = accounts[from] else { throw ... }`.
2. Validate everything first, then modify the dictionary.
3. Use `accounts[to, default: 0] += amount` to add without force unwrapping.

## Tests
```test name="Successful transfer"
@@append
var accounts = ["ada": 100, "bob": 20]
try transfer(30, from: "ada", to: "bob", in: &accounts)
print(accounts["ada"]!, accounts["bob"]!)
@@expect
70 50
```
```test name="Errors leave balances unchanged"
@@append
var accounts = ["ada": 100, "bob": 20]
for (amount, from, to) in [(500, "ada", "bob"), (5, "eve", "bob"), (0, "ada", "bob"), (1, "ada", "zed")] {
    do {
        try transfer(amount, from: from, to: to, in: &accounts)
        print("ok")
    } catch {
        print(error)
    }
}
print(accounts["ada"]!, accounts["bob"]!)
@@expect
insufficientFunds(available: 100)
unknownAccount("eve")
invalidAmount
unknownAccount("zed")
100 20
```
