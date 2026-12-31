## Un proprietario alla volta

Ogni valore in Rust ha esattamente un **proprietario**. Quando il proprietario esce dall'ambito, il valore viene rilasciato (la sua memoria viene liberata). Assegnare un valore sull'heap come una `String` a un'altra variabile **sposta** la proprietà:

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

I tipi semplici che vivono interamente sullo stack (`i32`, `f64`, `bool`, `char`) implementano `Copy`, quindi assegnarli li copia invece di spostarli.

## Prestito

Passare una `String` a una funzione la sposterebbe — e la perderesti. Invece la **prendi in prestito** con un riferimento:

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

Il borrow checker fa rispettare una regola: **molti lettori o un solo scrittore**. Finché un prestito `&mut` è vivo, nessun altro prestito dello stesso valore può essere usato. Questo rende impossibili le data race.

```rust error
fn main() {
    let mut list = vec![1, 2, 3];
    let first = &list[0];      // shared borrow
    list.push(4);              // needs a mutable borrow while `first` is alive
    println!("{first}");
}
```

La soluzione è smettere di usare `first` prima di modificare, oppure copiarne fuori il valore: `let first = list[0];`.

## Slice: prendere in prestito una parte di un valore

`&str` è una vista presa in prestito su una stringa, `&[T]` su un array o un vettore. Preferiscili nei parametri: accettano sia dati posseduti sia presi in prestito.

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
? Quali righe compilano, dato `let s = String::from("x");`?
+ `let t = &s; let u = &s;`
+ `let t = s.clone(); println!("{s}");`
- `let t = s; println!("{s}");`
- `let r = &mut s;` (con `s` non dichiarato `mut`)
> Molti prestiti condivisi vanno bene; dopo uno spostamento `s` non è più utilizzabile; `&mut` richiede un binding `mut`.
```

```quiz id=rust-own-q2 type=predict skill=rust-ownership lang=rust
? Che cosa stampa?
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
> La proprietà entra nella funzione ed esce di nuovo tramite il valore restituito.
```

```exercise
rust-ex-longest-word
```

> [!SUMMARY]
> - Ogni valore ha un proprietario; assegnare dati sull'heap li sposta.
> - Prendi in prestito con `&` (condiviso) o `&mut` (esclusivo) — mai entrambi insieme.
> - Accetta `&str`/`&[T]` nei parametri; restituisci valori posseduti quando chi chiama deve tenerli.
