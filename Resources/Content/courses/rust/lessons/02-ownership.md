## One owner at a time

Every value in Rust has exactly one **owner**. When the owner goes out of scope, the value is dropped (its memory is freed). Assigning a heap value such as a `String` to another variable **moves** ownership:

```rust
fn main() {
    let a = String::from("hello");
    let b = a;                 // ownership moves to b
    println!("{b}");
    // println!("{a}");        // error[E0382]: borrow of moved value: `a`
    let c = b.clone();         // an explicit deep copy
    println!("{b} {c}");
}
```

Simple types that live entirely on the stack (`i32`, `f64`, `bool`, `char`) implement `Copy`, so assigning them copies instead of moving.

## Borrowing

Passing a `String` to a function would move it — and you would lose it. Instead, you **borrow** it with a reference:

```rust
fn length(text: &String) -> usize {      // shared borrow: read-only
    text.len()
}

fn shout(text: &mut String) {             // mutable borrow: may change it
    text.push('!');
}

fn main() {
    let mut greeting = String::from("hi");
    println!("{}", length(&greeting));
    shout(&mut greeting);
    println!("{greeting}");
}
```

The borrow checker enforces one rule: **many readers or one writer**. While a `&mut` borrow is alive, no other borrow of the same value may be used. This makes data races impossible.

```rust error
fn main() {
    let mut list = vec![1, 2, 3];
    let first = &list[0];      // shared borrow
    list.push(4);              // needs a mutable borrow while `first` is alive
    println!("{first}");
}
```

The fix is to stop using `first` before mutating, or to copy the value out: `let first = list[0];`.

## Slices: borrowing part of a value

`&str` is a borrowed view into a string, `&[T]` into an array or vector. Prefer them in parameters: they accept both owned and borrowed data.

```rust
fn first_word(s: &str) -> &str {
    s.split_whitespace().next().unwrap_or("")
}

fn main() {
    let sentence = String::from("borrow checker rules");
    let numbers = vec![4, 8, 15, 16];
    let middle: &[i32] = &numbers[1..3];
    println!("{} {:?}", first_word(&sentence), middle);
}
```

```quiz id=rust-own-q1 type=multiple skill=rust-ownership
? Which lines compile, given `let s = String::from("x");`?
+ `let t = &s; let u = &s;`
+ `let t = s.clone(); println!("{s}");`
- `let t = s; println!("{s}");`
- `let r = &mut s;` (with `s` not declared `mut`)
> Many shared borrows are fine; after a move `s` is unusable; `&mut` requires a `mut` binding.
```

```quiz id=rust-own-q2 type=predict skill=rust-ownership lang=rust
? What does this print?
~~~
fn add_exclamation(mut s: String) -> String {
    s.push('!');
    s
}
fn main() {
    let a = String::from("wow");
    let b = add_exclamation(a);
    let c = &b;
    println!("{} {}", b.len(), c);
}
~~~
= 4 wow!
> Ownership moves into the function and back out through the return value.
```

```exercise
rust-ex-longest-word
```

> [!SUMMARY]
> - Each value has one owner; assignment of heap data moves it.
> - Borrow with `&` (shared) or `&mut` (exclusive) — never both at once.
> - Accept `&str`/`&[T]` in parameters; return owned values when the caller should keep them.
