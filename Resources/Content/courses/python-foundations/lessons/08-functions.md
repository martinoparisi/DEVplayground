## Naming a piece of logic

A **function** packages a few lines of code under a name so you can run them whenever you need, with different inputs. You have used built-in functions (`print`, `len`, `int`); now you will write your own.

```python
def greet(name):
    message = f"Hello, {name}!"
    return message

print(greet("Ada"))
print(greet("Linus"))
```

- `def` starts the definition, followed by the function name and its **parameters** in parentheses.
- The indented body runs only when the function is **called**.
- `return` sends a value back to the caller and ends the function.

Defining a function does not run it. Calling `greet("Ada")` binds the parameter `name` to the **argument** `"Ada"`, runs the body, and the call expression evaluates to the returned value.

## return is not print

This is the most important distinction in this lesson. `print` shows a value to a human; `return` hands a value back to the code that called the function, so it can be stored, combined or tested.

```python
def area_printed(w, h):
    print(w * h)

def area_returned(w, h):
    return w * h

total = area_returned(3, 4) + area_returned(2, 5)
print("Total area:", total)

result = area_printed(3, 4)
print("area_printed gave back:", result)
```

A function without `return` returns `None`. `area_printed` displays 12, but its *value* is `None`, so you cannot add it to anything.

> [!MISTAKE] Printing instead of returning
> Exercises that test your functions call them and check the **returned** value. A function that prints the right answer but returns `None` fails those tests — and is harder to reuse in real code.

```quiz id=py-fn-q1 type=predict skill=py-functions
? What does this print?
~~~
def double(x):
    return x * 2
    print("never")

y = double(double(3))
print(y)
~~~
= 12
> `return` ends the function, so `print("never")` is unreachable. `double(3)` is 6, and `double(6)` is 12.
```

## Default and keyword arguments

Parameters can have **default values**, used when the caller omits that argument. Callers can also pass arguments **by name**, in any order:

```python
def price_with_vat(net, rate=0.22, rounded=True):
    gross = net * (1 + rate)
    return round(gross, 2) if rounded else gross

print(price_with_vat(100))
print(price_with_vat(100, 0.10))
print(price_with_vat(net=100, rounded=False, rate=0.04))
```

Keyword arguments make calls self-documenting: `price_with_vat(100, rounded=False)` is clearer than a bare `False`.

## Scope: where names live

Names created inside a function (including parameters) are **local**: they exist only while the function runs and are invisible outside.

```python error
def make_total():
    subtotal = 40
    return subtotal + 2

print(make_total())
print(subtotal)
```

The last line fails with a `NameError`: `subtotal` belonged to the function call that has already finished. Functions should get data through **parameters** and give results back with **return** — not by reading and writing variables outside themselves. That is what makes them predictable and testable.

```quiz id=py-fn-q2 type=single skill=py-functions
? What is the value of `result`?
~~~
def show(x):
    print(x)

result = show(5)
~~~
- `5`
+ `None`
- `"5"`
- It raises an error
> `show` prints 5 but has no `return`, so the call evaluates to `None`.
```

## Docstrings and small functions

A string right after the `def` line is a **docstring**: it documents what the function does and appears in `help()`. Keep functions small — one job each — and name them with verbs: `calculate_total`, `is_valid_email`, `format_date`.

```python
def is_even(n):
    """Return True if n is divisible by 2."""
    return n % 2 == 0

for n in range(5):
    print(n, is_even(n))
```

> [!TIP] Functions that answer yes/no
> Functions returning a boolean read best named `is_…`, `has_…` or `can_…`, and can return the comparison directly: `return n % 2 == 0` instead of an `if`/`else` returning `True`/`False`.

```quiz id=py-fn-q3 type=predict skill=py-functions
? What does this print?
~~~
def label(n, unit="item"):
    return f"{n} {unit}" + ("s" if n != 1 else "")

print(label(1))
print(label(3, unit="box"))
~~~
= 1 item
= 3 boxs
> Defaults apply when the argument is missing. The pluralisation rule is naive — "boxs" — a hint that real-world text rules deserve care.
```

```exercise
py-ex-is-prime
```

```exercise
py-ex-average
```

> [!SUMMARY]
> - `def name(params):` defines a function; calling it runs the body.
> - `return` gives a value back; without it, the call evaluates to `None`.
> - Defaults (`rate=0.22`) and keyword arguments (`rate=0.1`) make calls flexible and readable.
> - Variables created inside a function are local to that call.
