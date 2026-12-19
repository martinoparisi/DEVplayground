---
id: java-ex-bank
title: Bank account commands
kind: complete
difficulty: beginner
runtime: java
lesson: java-oop
skills: java-oop
---
## Description
Complete the `Account` class so the program processes commands from standard input:

- `deposit N` adds N cents (N must be > 0, otherwise print `invalid amount`);
- `withdraw N` removes N cents, or prints `insufficient funds` and changes nothing;
- `balance` prints the balance as `balance 12.34`.

`main` is already written. Don't make `balanceCents` public: all changes must go through methods.

## Objective
Encapsulate state and enforce rules inside the class.

## Starter
```java file=Main.java
import java.util.Scanner;

public class Main {
    static class Account {
        private long balanceCents;

        boolean deposit(long cents) {
            return true;
        }

        boolean withdraw(long cents) {
            return true;
        }

        String balance() {
            return "balance 0.00";
        }
    }

    public static void main(String[] args) {
        Account account = new Account();
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            String command = in.next();
            switch (command) {
                case "deposit" -> { if (!account.deposit(in.nextLong())) System.out.println("invalid amount"); }
                case "withdraw" -> { if (!account.withdraw(in.nextLong())) System.out.println("insufficient funds"); }
                case "balance" -> System.out.println(account.balance());
                default -> System.out.println("unknown command " + command);
            }
        }
    }
}
```

## Solution
```java file=Main.java
import java.util.Scanner;

public class Main {
    static class Account {
        private long balanceCents;

        boolean deposit(long cents) {
            if (cents <= 0) return false;
            balanceCents += cents;
            return true;
        }

        boolean withdraw(long cents) {
            if (cents <= 0 || cents > balanceCents) return false;
            balanceCents -= cents;
            return true;
        }

        String balance() {
            return String.format("balance %d.%02d", balanceCents / 100, balanceCents % 100);
        }
    }

    public static void main(String[] args) {
        Account account = new Account();
        Scanner in = new Scanner(System.in);
        while (in.hasNext()) {
            String command = in.next();
            switch (command) {
                case "deposit" -> { if (!account.deposit(in.nextLong())) System.out.println("invalid amount"); }
                case "withdraw" -> { if (!account.withdraw(in.nextLong())) System.out.println("insufficient funds"); }
                case "balance" -> System.out.println(account.balance());
                default -> System.out.println("unknown command " + command);
            }
        }
    }
}
```

## Explanation
The methods return `false` instead of modifying the balance when a rule would be broken, so the object can never reach an invalid state. Storing cents as a `long` avoids floating-point rounding problems with money.

## Hints
1. Reject non-positive deposits by returning `false`.
2. In `withdraw`, compare with `balanceCents` before subtracting.
3. Format with `String.format("balance %d.%02d", cents / 100, cents % 100)`.

## Tests
```test name="Session"
@@stdin
deposit 1050
withdraw 300
balance
withdraw 5000
deposit -5
balance
@@expect
balance 7.50
insufficient funds
invalid amount
balance 7.50
```
```test name="Empty account" hidden
@@stdin
balance
withdraw 1
@@expect
balance 0.00
insufficient funds
```
