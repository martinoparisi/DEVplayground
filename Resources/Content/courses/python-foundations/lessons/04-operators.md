## Arithmetic operators

An **expression** is anything Python can evaluate to a value: `3`, `price * 2`, `len(name) > 3`. Operators combine smaller expressions into bigger ones.

| Operator | Meaning | Example | Result |
|----------|---------|---------|--------|
| `+` `-` `*` | Add, subtract, multiply | `7 * 3` | `21` |
| `/` | Division (always a float) | `7 / 2` | `3.5` |
| `//` | Floor division | `7 // 2` | `3` |
| `%` | Remainder (modulo) | `7 % 2` | `1` |
| `**` | Power | `2 ** 10` | `1024` |

`//` and `%` are a pair: for positive numbers, `a == (a // b) * b + a % b`. They solve everyday problems such as converting units:

```python
total_seconds = 7384
hours = total_seconds // 3600
minutes = (total_seconds % 3600) // 60
seconds = total_seconds % 60
print(hours, minutes, seconds)
```

`%` is also how you test divisibility: `n % 2 == 0` is true exactly when `n` is even, and `n % 10` gives the last digit of `n`.

```quiz id=py-op-q1 type=predict skill=py-operators
? What does this print?
~~~
print(17 // 5, 17 % 5, 17 / 5)
~~~
= 3 2 3.4
> 5 fits into 17 three times (15), leaving 2. Regular division always produces a float.
```

## Precedence

Python follows the usual mathematical order: `**` first, then `*`, `/`, `//`, `%`, then `+` and `-`. Operators with the same precedence are evaluated left to right (except `**`, which goes right to left). Parentheses override everything — and make intent obvious to the reader.

```python
print(2 + 3 * 4)
print((2 + 3) * 4)
print(2 ** 3 ** 2)
print(-2 ** 2)
```

The last line surprises many people: `**` binds tighter than the unary minus, so `-2 ** 2` means `-(2 ** 2)`, which is `-4`.

## Augmented assignment

Updating a variable with an operator is so common that Python has a shorthand: `x += 1` means `x = x + 1`. The same works for `-=`, `*=`, `/=`, `//=`, `%=` and `**=`.

```python
balance = 100
balance -= 30
balance *= 2
print(balance)
```

## Comparisons

Comparison operators produce booleans: `==` (equal), `!=` (not equal), `<`, `<=`, `>`, `>=`. Python lets you **chain** them, which reads like maths:

```python
temperature = 22
print(18 <= temperature <= 26)
print(temperature != 22)
```

> [!MISTAKE] `=` versus `==`
> `=` assigns, `==` compares. `if x = 5:` is a SyntaxError; you meant `if x == 5:`.

## Logical operators

`and`, `or` and `not` combine booleans:

- `a and b` is true only if **both** are true.
- `a or b` is true if **at least one** is true.
- `not a` flips the value.

```python
age = 19
has_ticket = True
print(age >= 18 and has_ticket)
print(age < 12 or age > 65)
print(not has_ticket)
```

Precedence among them is `not`, then `and`, then `or`. Python also **short-circuits**: in `a and b`, if `a` is false, `b` is never evaluated. This lets you guard risky checks, e.g. `count > 0 and total / count > 10` never divides by zero.

```quiz id=py-op-q2 type=single skill=py-operators
? What is the value of `True or False and False`?
+ `True`
- `False`
> `and` binds tighter than `or`, so this is `True or (False and False)` → `True or False` → `True`.
```

```quiz id=py-op-q3 type=fill skill=py-operators
? Fill the blank so the expression is `True` exactly when `n` is a multiple of 3: `n ___ 3 == 0`
= %
> The remainder of dividing a multiple of 3 by 3 is zero.
```

```quiz id=py-op-q4 type=predict skill=py-operators
? What does this print?
~~~
x = 10
x += 5
x //= 4
print(x, 2 + 3 * x ** 2)
~~~
= 3 29
> 10 + 5 = 15, then 15 // 4 = 3. Then `x ** 2` is 9, times 3 is 27, plus 2 is 29.
```

```exercise
py-ex-seconds
```

> [!SUMMARY]
> - `/` always gives a float; `//` and `%` give quotient and remainder.
> - Precedence: `**` > `* / // %` > `+ -`; use parentheses for clarity.
> - `x += 1` updates a variable in place.
> - Comparisons give booleans and can be chained; combine them with `not`, `and`, `or` (which short-circuit).
