## Safe by default

Rust gives you C-like speed without a garbage collector, and catches whole classes of bugs — dangling pointers, data races, using freed memory — **at compile time**. The price is a stricter compiler. Its error messages are famously helpful: read them carefully.

```rust
fn main() {
    let name = "Ferris";
    let mut age = 7;        // `mut` makes a binding changeable
    age += 1;
    println!("{name} is {age} years old");
    println!("{} squared is {}", age, square(age));
}

fn square(x: i32) -> i32 {
    x * x                   // no semicolon: this expression is the return value
}
```

- Bindings are **immutable** unless declared `mut`. Immutability is the default because most values never change.
- Types are inferred (`age` is `i32`), but function signatures must spell them out.
- `println!` is a **macro** (note the `!`); `{}` or `{name}` are placeholders.

## Everything is an expression

`if`, `match` and blocks produce values, so you rarely need temporary variables:

```rust
fn main() {
    let n = 17;
    let kind = if n % 2 == 0 { "even" } else { "odd" };
    println!("{n} is {kind}");

    let mut total = 0;
    for i in 1..=5 {          // 1, 2, 3, 4, 5 (..= includes the end)
        total += i;
    }
    let mut countdown = 3;
    while countdown > 0 {
        print!("{countdown} ");
        countdown -= 1;
    }
    println!("liftoff! total = {total}");
}
```

Integer types have explicit sizes: `i32`, `u8`, `i64`, `usize` (for lengths and indexes)… Arithmetic overflow panics in debug builds instead of silently wrapping.

```quiz id=rust-basics-q1 type=predict skill=rust-basics lang=rust
? What does this print?
~~~
fn main() {
    let x = 5;
    let x = x * 2;      // shadowing: a new binding with the same name
    let y = {
        let x = x + 1;
        x * 10
    };
    println!("{x} {y}");
}
~~~
= 10 110
> The inner block shadows `x` only inside the braces; its last expression becomes `y`.
```

```quiz id=rust-basics-q2 type=single skill=rust-basics
? Why does `let count = 0; count += 1;` fail to compile?
+ `count` is immutable; it must be declared `let mut count`
- Rust has no `+=` operator
- Integers must be annotated with a type
> Bindings are immutable by default.
```

> [!NOTE] Running Rust here
> Rust code is compiled with `rustc` if you installed it with rustup, or inside the optional `rust:1-alpine` Docker image (Settings › Runtimes).

```exercise
rust-ex-fizzbuzz
```

> [!SUMMARY]
> - `let` is immutable; `let mut` is mutable; shadowing re-binds a name.
> - Functions declare parameter and return types; the last expression is returned.
> - `if`, blocks and `match` are expressions that produce values.
