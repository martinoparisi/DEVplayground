## Bundling data and behaviour

So far data (dicts, lists) and functions have lived separately. A **class** bundles them: it defines a new type whose **objects** carry their own data (**attributes**) and the operations on that data (**methods**).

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

- `class BankAccount:` defines the type. Class names use **CapitalizedWords**.
- `__init__` is the **initialiser**: it runs when you create an object with `BankAccount(...)` and sets up its attributes.
- Every object has its own attributes: `account` and `other` have separate balances.

## What `self` is

Methods receive the object they were called on as their first parameter, named `self` by convention. `account.deposit(50)` is really `BankAccount.deposit(account, 50)`. Inside the method, `self.balance` means "the balance of *this* account".

> [!MISTAKE] Forgetting `self`
> Writing `balance += amount` inside a method refers to a local variable, not the attribute, and fails. Defining `def deposit(amount):` without `self` makes the call pass too many arguments. Attributes are always `self.something`.

```quiz id=py-oop-q1 type=predict skill=py-oop
? What does this print?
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
> Each object has its own `value`. `a` goes 0 → 1 → 6; `b` goes 0 → 1.
```

## Protecting invariants

An **invariant** is a rule that must always hold — "a balance never goes negative". Methods are the right place to enforce it, so no caller can break the rule by accident:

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

## Readable objects: `__str__` and `__repr__`

Printing an object shows something like `<__main__.Point object at 0x…>` unless you define how it should look. **Dunder** (double underscore) methods hook into Python's built-in behaviour:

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

`__repr__` is used for debugging output and inside containers; `__str__`, if defined, is used by `print` and `str()`.

> [!DETAILS] Dataclasses: less boilerplate
> For classes that mostly hold data, the standard library's `dataclasses` module writes `__init__` and `__repr__` for you:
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
? Inside `def deposit(self, amount):`, what does `self` refer to when you call `savings.deposit(10)`?
- The `BankAccount` class itself
+ The `savings` object
- The number 10
- A copy of `savings`
> The object before the dot is passed as `self`. Changes to `self.balance` change that same object.
```

```quiz id=py-oop-q3 type=truefalse skill=py-oop
? Two objects created from the same class share the same attribute values.
= false
> Attributes set on `self` in `__init__` belong to each object individually.
```

> [!PRACTICE] When to write a class
> Reach for a class when several functions keep passing the same group of data around, or when data has rules that must never be broken (an account balance, a game board, a shopping cart). For a one-off script, functions and dicts are often enough.

```exercise
py-ex-shopping-cart
```

> [!SUMMARY]
> - A class defines a type; objects are instances with their own attributes.
> - `__init__(self, …)` sets up a new object; methods take `self` first.
> - Validate in methods to protect invariants; raise exceptions for invalid operations.
> - `__repr__`/`__str__` control how objects print; `@dataclass` removes boilerplate for data-holding classes.
