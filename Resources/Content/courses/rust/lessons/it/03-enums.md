## Struct e metodi

Una `struct` raggruppa campi con un nome; un blocco `impl` collega dei metodi. `&self` prende in prestito l'istanza, `&mut self` la prende in prestito in modo modificabile, e le funzioni senza `self` (come `new`) sono funzioni associate chiamate con `Tipo::nome`.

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

`#[derive(Debug)]` chiede al compilatore di generare la formattazione `{:?}`.

## Gli enum portano dati

Un `enum` di Rust elenca le possibili **varianti** di un valore, e ogni variante può contenere dati diversi. È perfetto per «una di queste figure» o «uno di questi comandi»:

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

Il `match` deve essere **esaustivo**: dimentica una variante e il programma non compila. Gli schemi possono destrutturare i campi, legare variabili e aggiungere condizioni `if`; `_` corrisponde a qualsiasi cosa.

```quiz id=rust-enums-q1 type=predict skill=rust-enums lang=rust
? Che cosa stampa?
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
> Intervalli, alternative con `|` e il pigliatutto `_` sono tutti schemi.
```

```quiz id=rust-enums-q2 type=truefalse skill=rust-enums
? Se aggiungi una nuova variante a un enum, ogni `match` su di esso senza un ramo `_` smette di compilare finché non gestisci il nuovo caso.
= true
> Il controllo di esaustività trasforma «ho dimenticato un caso» in un errore di compilazione.
```

```exercise
rust-ex-shapes
```

> [!SUMMARY]
> - `struct` + `impl` = dati con metodi; `&self`, `&mut self`, `Self`.
> - Le varianti degli enum possono portare dati diversi; `match` le destruttura.
> - I match sono esaustivi, quindi il compilatore tiene traccia di ogni caso per te.
