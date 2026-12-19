## Niente null: Option

Rust non ha `null`. Un valore che potrebbe mancare ha tipo `Option<T>`, che è `Some(valore)` oppure `None`. Il compilatore ti obbliga a gestire `None` prima di usare il valore.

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

## Errori recuperabili: Result

Le operazioni che possono fallire restituiscono `Result<T, E>`: `Ok(valore)` oppure `Err(errore)`. L'operatore `?` spacchetta un `Ok` oppure restituisce subito l'`Err` dalla funzione corrente, il che mantiene breve la gestione degli errori:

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

`unwrap()` ed `expect("msg")` trasformano un `Err`/`None` in un **panic** (il programma si ferma). Usali negli esperimenti veloci e nei test, non per l'input che non controlli.

## Trait: comportamento condiviso

Un **trait** dichiara metodi che più tipi implementano — come un'interface. Le funzioni generiche possono accettare «qualsiasi tipo che implementi questo trait»:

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
? Dentro una funzione che restituisce `Result<i32, String>`, che cosa fa `let n = text.parse::<i32>().map_err(|e| e.to_string())?;` quando l'analisi fallisce?
+ Restituisce subito dalla funzione un `Err` con il messaggio d'errore
- Va in panic e ferma il programma
- Imposta `n` a 0
- Restituisce `None`
> `?` propaga l'errore a chi chiama; `map_err` prima lo converte nel tipo d'errore della funzione.
```

```quiz id=rust-err-q2 type=predict skill=rust-errors lang=rust
? Che cosa stampa?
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
> `and_then` concatena operazioni che possono restituire ciascuna None: 20 → 10 → 5, ma 6 → 3 → None.
```

```exercise
rust-ex-parse-scores
```

> [!SUMMARY]
> - `Option<T>` sostituisce null; `Result<T, E>` sostituisce le eccezioni per i fallimenti previsti.
> - `?` propaga gli errori; `unwrap` va in panic — tienilo per il codice che davvero non può fallire.
> - I trait definiscono comportamenti condivisi; i parametri `impl Trait` accettano qualsiasi implementazione.
