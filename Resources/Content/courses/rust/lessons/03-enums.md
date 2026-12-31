## Structs and methods

A `struct` groups named fields; an `impl` block attaches methods. `&self` borrows the instance, `&mut self` borrows it mutably, and functions without `self` (like `new`) are associated functions called with `Type::name`.

```rust
#[derive(Debug)]
struct Rectangle {
    width: u32,
    height: u32,
}

impl Rectangle {
    fn new(width: u32, height: u32) -> Self {
        Rectangle { width, height }
    }
    fn area(&self) -> u32 {
        self.width * self.height
    }
    fn scale(&mut self, factor: u32) {
        self.width *= factor;
        self.height *= factor;
    }
}

fn main() {
    let mut r = Rectangle::new(3, 4);
    r.scale(2);
    println!("{:?} has area {}", r, r.area());
}
```

`#[derive(Debug)]` asks the compiler to generate the `{:?}` formatting.

## Enums carry data

A Rust `enum` lists the possible **variants** of a value, and each variant may hold different data. It is perfect for "one of these shapes" or "one of these commands":

```rust
enum Command {
    Move { x: i32, y: i32 },
    Say(String),
    Quit,
}

fn describe(cmd: &Command) -> String {
    match cmd {
        Command::Move { x, y } if *x == 0 && *y == 0 => "stay".to_string(),
        Command::Move { x, y } => format!("move to ({x}, {y})"),
        Command::Say(text) => format!("say \"{text}\""),
        Command::Quit => "quit".to_string(),
    }
}

fn main() {
    let commands = vec![Command::Move { x: 1, y: 2 }, Command::Say("hi".into()), Command::Move { x: 0, y: 0 }, Command::Quit];
    for c in &commands {
        println!("{}", describe(c));
    }
}
```

`match` must be **exhaustive**: forget a variant and the program doesn't compile. Patterns can destructure fields, bind variables and add `if` guards; `_` matches anything.

```quiz id=rust-enums-q1 type=predict skill=rust-enums lang=rust
? What does this print?
~~~
fn classify(n: i32) -> &'static str {
    match n {
        i32::MIN..=-1 => "negative",
        0 => "zero",
        1 | 2 | 3 => "small",
        _ => "large",
    }
}
fn main() {
    println!("{} {} {}", classify(-4), classify(2), classify(40));
}
~~~
= negative small large
> Ranges, alternatives with `|` and the catch-all `_` are all patterns.
```

```quiz id=rust-enums-q2 type=truefalse skill=rust-enums
? If you add a new variant to an enum, every `match` on it without a `_` arm stops compiling until you handle the new case.
= true
> Exhaustiveness checking turns "forgot a case" into a compile error.
```

```exercise
rust-ex-shapes
```

> [!SUMMARY]
> - `struct` + `impl` = data with methods; `&self`, `&mut self`, `Self`.
> - Enum variants can carry different data; `match` destructures them.
> - Matches are exhaustive, so the compiler tracks every case for you.
