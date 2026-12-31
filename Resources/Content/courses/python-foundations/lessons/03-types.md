## Every value has a type

A value's **type** decides what you can do with it. You can multiply numbers, but what would it mean to multiply two names? Python has a handful of basic types you will use constantly:

| Type | Meaning | Examples |
|------|---------|----------|
| `int` | Whole numbers, any size | `0`, `-7`, `2026`, `10**30` |
| `float` | Numbers with a fractional part | `3.14`, `-0.5`, `1e6` |
| `str` | Text (a sequence of characters) | `"hi"`, `'Ciao'`, `""` |
| `bool` | Truth values | `True`, `False` |

The built-in function `type()` tells you the type of any value:

```python
print(type(42))
print(type(3.0))
print(type("42"))
print(type(True))
```

Notice that `"42"` is a `str`: the quotes make it text, even if the characters happen to be digits.

## Types change what operators do

The same operator can mean different things for different types. `+` adds numbers but **joins** (concatenates) strings, and `*` repeats a string:

```python
print(2 + 3)
print("2" + "3")
print("ha" * 3)
```

Mixing them without converting is an error, because Python refuses to guess whether you wanted `"23"` or `5`:

```python error
age = 19
print("Next year you will be " + age + 1)
```

`TypeError: can only concatenate str (not "int") to str` — the program tried to join a string with an integer.

## Converting between types

Conversion functions build a value of one type from another:

```python
print(int("42") + 1)
print(float("2.5") * 2)
print(str(19) + " years")
print(int(7.9))
print(round(7.9))
```

`int(7.9)` **truncates** toward zero, giving `7`; `round(7.9)` rounds to the nearest integer, giving `8`. Conversion fails loudly when the text is not a valid number: `int("seven")` raises a `ValueError`.

```quiz id=py-types-q1 type=predict skill=py-variables
? What does this print?
~~~
a = "5"
b = 2
print(a * b)
print(int(a) * b)
~~~
= 55
= 10
> `"5" * 2` repeats the string, giving `55`. After `int(a)` the value is the number 5, so the product is 10.
```

## Floats are approximations

Floats are stored in binary with limited precision, so many decimal fractions cannot be represented exactly:

```python
print(0.1 + 0.2)
print(0.1 + 0.2 == 0.3)
print(round(0.1 + 0.2, 2) == 0.3)
```

This is not a Python bug; it happens in every language that uses IEEE-754 floating point. For money, programs usually store whole cents as integers, or use Python's `decimal` module.

> [!WARNING] Comparing floats
> Avoid `==` between results of float calculations. Compare with a tolerance (`abs(a - b) < 1e-9`) or round first.

## Booleans

`bool` has exactly two values, `True` and `False` (capitalised). They are the result of comparisons and drive every decision a program makes:

```python
print(3 > 2)
print("apple" == "Apple")
print(type(10 > 5))
```

Booleans are also numbers in disguise: `True` behaves like `1` and `False` like `0`, so `sum([True, True, False])` is `2` — a handy way to count how many conditions hold.

```quiz id=py-types-q2 type=single skill=py-variables
? What is `type(input("Age? "))` when the user types `19`?
- `int`
+ `str`
- `float`
- It depends on what the user types
> `input()` always returns a string. You must convert it with `int()` to do arithmetic.
```

```quiz id=py-types-q3 type=multiple skill=py-variables
? Which expressions raise an error? Select all that apply.
+ `"Score: " + 10`
- `"Score: " + str(10)`
+ `int("3.5")`
- `float("3.5")`
> Joining `str` and `int` needs an explicit conversion. `int()` only accepts text that looks like a whole number; use `float()` first, or `int(float("3.5"))`.
```

> [!MISTAKE] Forgetting to convert input
> `input()` returns text. `input("Age? ") + 1` fails, and `input("A? ") + input("B? ")` joins text (`"2" + "3"` → `"23"`) instead of adding.

```exercise
py-ex-temperature
```

> [!SUMMARY]
> - The basic types are `int`, `float`, `str` and `bool`; `type()` reveals them.
> - Operators depend on types: `+` adds numbers but joins strings.
> - Convert explicitly with `int()`, `float()`, `str()`; invalid text raises `ValueError`.
> - Floats are approximate — don't compare them with `==`.
