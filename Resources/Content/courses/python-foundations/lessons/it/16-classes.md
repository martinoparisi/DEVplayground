## Unire dati e comportamento

Finora i dati (dizionari, liste) e le funzioni sono vissuti separati. Una **classe** li unisce: definisce un nuovo tipo i cui **oggetti** portano con sé i propri dati (**attributi**) e le operazioni su quei dati (**metodi**).

```python
class BankAccount:
    def __init__(self, owner, balance=0):
        self.owner = owner
        self.balance = balance

    def deposit(self, amount):
        self.balance += amount

account = BankAccount("Ada", 100)
account.deposit(50)
print(account.owner, account.balance)

other = BankAccount("Linus")
print(other.balance)
```

- `class BankAccount:` definisce il tipo. I nomi delle classi usano le **ParoleConMaiuscola**.
- `__init__` è l'**inizializzatore**: viene eseguito quando crei un oggetto con `BankAccount(...)` e ne imposta gli attributi.
- Ogni oggetto ha i propri attributi: `account` e `other` hanno saldi separati.

## Che cos'è `self`

I metodi ricevono come primo parametro l'oggetto su cui sono stati chiamati, per convenzione chiamato `self`. `account.deposit(50)` in realtà è `BankAccount.deposit(account, 50)`. Dentro il metodo, `self.balance` significa «il saldo di *questo* conto».

> [!MISTAKE] Dimenticare `self`
> Scrivere `balance += amount` dentro un metodo si riferisce a una variabile locale, non all'attributo, e fallisce. Definire `def deposit(amount):` senza `self` fa sì che la chiamata passi troppi argomenti. Gli attributi sono sempre `self.qualcosa`.

```quiz id=py-oop-q1 type=predict skill=py-oop
? Che cosa stampa?
~~~
class Counter:
    def __init__(self):
        self.value = 0

    def increment(self, step=1):
        self.value += step
        return self.value

a = Counter()
b = Counter()
a.increment()
a.increment(5)
b.increment()
print(a.value, b.value)
~~~
= 6 1
> Ogni oggetto ha il proprio `value`. `a` passa da 0 → 1 → 6; `b` da 0 → 1.
```

## Proteggere gli invarianti

Un **invariante** è una regola che deve valere sempre — «un saldo non diventa mai negativo». I metodi sono il posto giusto per farla rispettare, così nessuno che li chiama può violarla per sbaglio:

```python
class BankAccount:
    def __init__(self, owner, balance=0):
        if balance < 0:
            raise ValueError("initial balance cannot be negative")
        self.owner = owner
        self.balance = balance

    def withdraw(self, amount):
        if amount <= 0:
            raise ValueError("amount must be positive")
        if amount > self.balance:
            raise ValueError("insufficient funds")
        self.balance -= amount

acct = BankAccount("Ada", 80)
acct.withdraw(30)
try:
    acct.withdraw(100)
except ValueError as e:
    print("Refused:", e)
print(acct.balance)
```

## Oggetti leggibili: `__str__` e `__repr__`

Stampare un oggetto mostra qualcosa come `<__main__.Point object at 0x…>`, a meno che tu non definisca come deve apparire. I metodi **dunder** (doppio trattino basso) si agganciano al comportamento predefinito di Python:

```python
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def __repr__(self):
        return f"Point({self.x}, {self.y})"

    def distance_to(self, other):
        return ((self.x - other.x) ** 2 + (self.y - other.y) ** 2) ** 0.5

p = Point(0, 0)
q = Point(3, 4)
print(p, q, p.distance_to(q))
```

`__repr__` si usa per l'output di debug e dentro i contenitori; `__str__`, se definito, lo usano `print` e `str()`.

> [!DETAILS] Dataclass: meno codice ripetitivo
> Per le classi che contengono soprattutto dati, il modulo `dataclasses` della libreria standard scrive `__init__` e `__repr__` al posto tuo:
>
> ```python
> from dataclasses import dataclass
>
> @dataclass
> class Book:
>     title: str
>     pages: int
>
> print(Book("Dune", 412))
> ```

```quiz id=py-oop-q2 type=single skill=py-oop
? Dentro `def deposit(self, amount):`, a cosa si riferisce `self` quando chiami `savings.deposit(10)`?
- Alla classe `BankAccount` stessa
+ All'oggetto `savings`
- Al numero 10
- A una copia di `savings`
> L'oggetto prima del punto viene passato come `self`. Le modifiche a `self.balance` cambiano proprio quell'oggetto.
```

```quiz id=py-oop-q3 type=truefalse skill=py-oop
? Due oggetti creati dalla stessa classe condividono gli stessi valori degli attributi.
= false
> Gli attributi impostati su `self` in `__init__` appartengono a ciascun oggetto separatamente.
```

> [!PRACTICE] Quando scrivere una classe
> Ricorri a una classe quando diverse funzioni continuano a passarsi lo stesso gruppo di dati, o quando i dati hanno regole che non devono mai essere violate (il saldo di un conto, una scacchiera, un carrello). Per uno script usa e getta, funzioni e dizionari spesso bastano.

```exercise
py-ex-shopping-cart
```

> [!SUMMARY]
> - Una classe definisce un tipo; gli oggetti sono istanze con i propri attributi.
> - `__init__(self, …)` prepara un nuovo oggetto; i metodi ricevono `self` per primo.
> - Valida nei metodi per proteggere gli invarianti; solleva eccezioni per le operazioni non valide.
> - `__repr__`/`__str__` decidono come si stampano gli oggetti; `@dataclass` elimina il codice ripetitivo per le classi che contengono dati.
