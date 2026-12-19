---
id: rust-ex-longest-word
title: Fix the borrow
kind: fix
difficulty: intermediate
runtime: rust
lesson: rust-ownership
skills: rust-ownership
---
## Description
`longest` should return the longest word of a sentence (the first one on ties) **without taking ownership** of the sentence, so `main` can still use it afterwards. The starter doesn't compile: fix it so the program prints both lines.

## Objective
Borrow with `&str` and return a slice that borrows from the input.

## Starter
```rust
fn longest(text: String) -> String {
    let mut best = "";
    for word in text.split_whitespace() {
        if word.len() > best.len() {
            best = word;
        }
    }
    best.to_string()
}

fn main() {
    let sentence = String::from("ownership makes memory safety automatic");
    let word = longest(sentence);
    println!("{word}");
    println!("{} characters in total", sentence.len());
}
```

## Solution
```rust
fn longest(text: &str) -> &str {
    let mut best = "";
    for word in text.split_whitespace() {
        if word.len() > best.len() {
            best = word;
        }
    }
    best
}

fn main() {
    let sentence = String::from("ownership makes memory safety automatic");
    let word = longest(&sentence);
    println!("{word}");
    println!("{} characters in total", sentence.len());
}
```

## Explanation
Taking `String` moves the sentence into `longest`, so `main` can no longer use it. Taking `&str` borrows it instead; the returned `&str` points into the same sentence, which is still alive in `main`.

## Hints
1. Read the compiler error: "borrow of moved value: `sentence`".
2. Change the parameter to `&str` and pass `&sentence`.
3. You can return `best` directly as a `&str` — no allocation needed.

## Tests
```test name="Program output"
@@expect
ownership
39 characters in total
```
