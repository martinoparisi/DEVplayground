---
id: rust-ex-parse-scores
title: Parse scores with Result
kind: write
difficulty: intermediate
runtime: rust
lesson: rust-errors
skills: rust-errors
---
## Description
Write `fn total(input: &str) -> Result<u32, String>` that sums comma-separated scores such as `"10, 20,5"`.

- Every score must be a whole number from 0 to 100.
- A value that isn't a number returns `Err(format!("not a number: {value}"))` (trimmed value).
- A number above 100 returns `Err(format!("out of range: {n}"))`.
- An empty input (or only spaces) returns `Ok(0)`.

## Objective
Use `Result`, `?` and `map_err` to report the first problem.

## Starter
```rust
fn total(input: &str) -> Result<u32, String> {
    let mut sum = 0;
    for part in input.split(',') {
        sum += part.trim().parse::<u32>().unwrap();
    }
    Ok(sum)
}
```

## Solution
```rust
fn total(input: &str) -> Result<u32, String> {
    if input.trim().is_empty() {
        return Ok(0);
    }
    let mut sum = 0;
    for part in input.split(',') {
        let value = part.trim();
        let n: u32 = value.parse().map_err(|_| format!("not a number: {value}"))?;
        if n > 100 {
            return Err(format!("out of range: {n}"));
        }
        sum += n;
    }
    Ok(sum)
}
```

## Explanation
`map_err` converts the parse error into our `String` error, and `?` returns it immediately. Range checks return `Err` explicitly. No `unwrap` means no panic, whatever the input.

## Hints
1. Handle the empty case first with `input.trim().is_empty()`.
2. `value.parse::<u32>().map_err(|_| format!(...))?` gives you the number or returns the error.
3. Check `n > 100` before adding.

## Tests
```test name="Valid input"
@@append
fn main() {
    println!("{:?} {:?}", total("10, 20,5"), total("  "));
}
@@expect
Ok(35) Ok(0)
```
```test name="Errors"
@@append
fn main() {
    println!("{:?}", total("10, abc, 20"));
    println!("{:?}", total("50, 101"));
}
@@expect
Err("not a number: abc")
Err("out of range: 101")
```
