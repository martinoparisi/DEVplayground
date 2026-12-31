---
id: rust-ex-fizzbuzz
title: FizzBuzz as an expression
kind: write
difficulty: beginner
runtime: rust
lesson: rust-basics
skills: rust-basics
---
## Description
Write `fn fizzbuzz(n: u32) -> String` that returns `"Fizz"` for multiples of 3, `"Buzz"` for multiples of 5, `"FizzBuzz"` for multiples of both, and the number itself otherwise. The tests call it from their own `main`.

## Objective
Use `if`/`else` (or `match`) as an expression and convert numbers to strings.

## Starter
```rust
fn fizzbuzz(n: u32) -> String {
    n.to_string()
}
```

## Solution
```rust
fn fizzbuzz(n: u32) -> String {
    match (n % 3, n % 5) {
        (0, 0) => "FizzBuzz".to_string(),
        (0, _) => "Fizz".to_string(),
        (_, 0) => "Buzz".to_string(),
        _ => n.to_string(),
    }
}
```

## Explanation
Matching on the tuple of remainders lists the four cases explicitly and in the right priority order; the compiler checks the match is exhaustive.

## Hints
1. Check divisibility with `n % 3 == 0`.
2. Test the "both" case first.
3. `"Fizz".to_string()` turns a string literal into an owned `String`.

## Tests
```test name="First fifteen"
@@append
fn main() {
    let line: Vec<String> = (1..=15).map(fizzbuzz).collect();
    println!("{}", line.join(" "));
}
@@expect
1 2 Fizz 4 Buzz Fizz 7 8 Fizz Buzz 11 Fizz 13 14 FizzBuzz
```
```test name="Large numbers" hidden
@@append
fn main() {
    println!("{} {} {}", fizzbuzz(300), fizzbuzz(101), fizzbuzz(99));
}
@@expect
FizzBuzz 101 Fizz
```
