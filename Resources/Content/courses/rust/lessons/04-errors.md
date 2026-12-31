## No null: Option

Rust has no `null`. A value that might be missing has type `Option<T>`, which is either `Some(value)` or `None`. The compiler forces you to handle `None` before using the value.

```rust
fn find_index(items: &[&str], wanted: &str) -> Option<usize> {
    for (i, item) in items.iter().enumerate() {
        if *item == wanted {
            return Some(i);
        }
    }
    None
}

fn main() {
    let names = ["ada", "grace", "linus"];
    match find_index(&names, "grace") {
        Some(i) => println!("found at {i}"),
        None => println!("missing"),
    }
    let position = find_index(&names, "alan").unwrap_or(999);
    println!("{position}");
    if let Some(i) = find_index(&names, "linus") {
        println!("linus is number {}", i + 1);
    }
}
```

## Recoverable errors: Result

Operations that can fail return `Result<T, E>`: `Ok(value)` or `Err(error)`. The `?` operator unwraps an `Ok` or returns the `Err` early from the current function, which keeps error handling short:

```rust
use std::num::ParseIntError;

fn parse_pair(text: &str) -> Result<(i32, i32), ParseIntError> {
    let mut parts = text.split(',');
    let a = parts.next().unwrap_or("").trim().parse::<i32>()?;
    let b = parts.next().unwrap_or("").trim().parse::<i32>()?;
    Ok((a, b))
}

fn main() {
    for input in ["3, 4", "7,x"] {
        match parse_pair(input) {
            Ok((a, b)) => println!("{a} + {b} = {}", a + b),
            Err(e) => println!("cannot parse {input:?}: {e}"),
        }
    }
}
```

`unwrap()` and `expect("msg")` turn an `Err`/`None` into a **panic** (the program stops). Use them in quick experiments and tests, not for input you don't control.

## Traits: shared behaviour

A **trait** declares methods that several types implement — like an interface. Generic functions can accept "any type implementing this trait":

```rust
trait Describe {
    fn describe(&self) -> String;
}

struct Dog;
struct Robot { id: u32 }

impl Describe for Dog {
    fn describe(&self) -> String { "a good dog".to_string() }
}
impl Describe for Robot {
    fn describe(&self) -> String { format!("robot #{}", self.id) }
}

fn introduce(thing: &impl Describe) {
    println!("This is {}", thing.describe());
}

fn main() {
    introduce(&Dog);
    introduce(&Robot { id: 42 });
}
```

```quiz id=rust-err-q1 type=single skill=rust-errors
? Inside a function returning `Result<i32, String>`, what does `let n = text.parse::<i32>().map_err(|e| e.to_string())?;` do when parsing fails?
+ Returns `Err` with the error message from the function immediately
- Panics and stops the program
- Sets `n` to 0
- Returns `None`
> `?` propagates the error to the caller; `map_err` converts it to the function's error type first.
```

```quiz id=rust-err-q2 type=predict skill=rust-errors lang=rust
? What does this print?
~~~
fn half(n: i32) -> Option<i32> {
    if n % 2 == 0 { Some(n / 2) } else { None }
}
fn main() {
    let a = half(20).and_then(half);
    let b = half(6).and_then(half);
    println!("{:?} {:?}", a, b);
}
~~~
= Some(5) None
> `and_then` chains operations that may each return None: 20 → 10 → 5, but 6 → 3 → None.
```

```exercise
rust-ex-parse-scores
```

> [!SUMMARY]
> - `Option<T>` replaces null; `Result<T, E>` replaces exceptions for expected failures.
> - `?` propagates errors; `unwrap` panics — keep it for code that truly cannot fail.
> - Traits define shared behaviour; `impl Trait` parameters accept any implementer.
