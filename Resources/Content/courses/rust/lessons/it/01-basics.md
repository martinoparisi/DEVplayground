## Sicuro per default

Rust ti dà una velocità simile al C senza garbage collector, e trova intere categorie di bug — puntatori pendenti, data race, uso di memoria già liberata — **in fase di compilazione**. Il prezzo è un compilatore più severo. I suoi messaggi d'errore sono famosi per quanto sono utili: leggili con attenzione.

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

- I binding sono **immutabili** a meno che non siano dichiarati `mut`. L'immutabilità è il default perché la maggior parte dei valori non cambia mai.
- I tipi vengono dedotti (`age` è `i32`), ma le firme delle funzioni devono scriverli per esteso.
- `println!` è una **macro** (nota il `!`); `{}` o `{name}` sono segnaposto.

## Tutto è un'espressione

`if`, `match` e i blocchi producono valori, quindi raramente servono variabili temporanee:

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

I tipi interi hanno dimensioni esplicite: `i32`, `u8`, `i64`, `usize` (per lunghezze e indici)… L'overflow aritmetico provoca un panic nelle build di debug invece di ricominciare da capo in silenzio.

```quiz id=rust-basics-q1 type=predict skill=rust-basics lang=rust
? Che cosa stampa?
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
> Il blocco interno oscura `x` solo dentro le graffe; la sua ultima espressione diventa `y`.
```

```quiz id=rust-basics-q2 type=single skill=rust-basics
? Perché `let count = 0; count += 1;` non compila?
+ `count` è immutabile; va dichiarato `let mut count`
- Rust non ha l'operatore `+=`
- Gli interi vanno annotati con un tipo
> I binding sono immutabili per default.
```

> [!NOTE] Eseguire Rust qui
> Il codice Rust viene compilato con `rustc` se l'hai installato con rustup, oppure dentro l'immagine Docker facoltativa `rust:1-alpine` (Impostazioni › Runtime).

```exercise
rust-ex-fizzbuzz
```

> [!SUMMARY]
> - `let` è immutabile; `let mut` è modificabile; lo shadowing ricollega un nome.
> - Le funzioni dichiarano i tipi dei parametri e del ritorno; l'ultima espressione viene restituita.
> - `if`, i blocchi e `match` sono espressioni che producono valori.
