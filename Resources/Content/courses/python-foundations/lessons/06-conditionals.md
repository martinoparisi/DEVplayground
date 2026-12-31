## Choosing what to run

Until now every line ran every time. Real programs react: they reject a wrong password, apply a discount only to members, print "freezing" only when it is cold. The `if` statement runs a block of code only when a condition is true:

```python
temperature = -3

if temperature < 0:
    print("Freezing! Watch out for ice.")
    print("Wear gloves.")

print("Have a nice day.")
```

The colon `:` ends the condition line, and the **indented** lines below form the block that belongs to the `if`. Python uses indentation — conventionally 4 spaces — to know where a block starts and ends. The last `print` is not indented, so it always runs.

> [!MISTAKE] Inconsistent indentation
> Every line in a block must be indented by the same amount. Mixing 2 and 4 spaces, or forgetting to indent after a colon, causes an `IndentationError`.

## else and elif

`else` gives an alternative when the condition is false. `elif` ("else if") adds more conditions, tested in order:

```python
score = 74

if score >= 90:
    grade = "A"
elif score >= 75:
    grade = "B"
elif score >= 60:
    grade = "C"
else:
    grade = "F"

print(grade)
```

Python checks the conditions **top to bottom** and runs only the **first** block whose condition is true; the rest are skipped. That is why order matters: if `score >= 60` came first, a score of 95 would get a C.

```quiz id=py-if-q1 type=predict skill=py-control
? What does this print?
~~~
x = 15
if x > 10:
    print("big")
elif x > 5:
    print("medium")
if x % 2 == 1:
    print("odd")
else:
    print("even")
~~~
= big
= odd
> The first `if`/`elif` chain runs only its first true branch ("big"). The second `if` is a separate statement, evaluated independently.
```

## Nested conditions

Blocks can contain other `if` statements. Nesting is useful but deep nesting gets hard to read; combining conditions with `and`/`or` often flattens it.

```python
age = 16
with_parent = True

if age >= 18:
    print("Admitted")
else:
    if with_parent:
        print("Admitted with a parent")
    else:
        print("Not admitted")

# Equivalent, flatter:
if age >= 18 or with_parent:
    print("Admitted (one way or another)")
```

## Truthiness

An `if` does not strictly need a boolean. Python treats some values as **falsy**: `False`, `0`, `0.0`, `""` (empty string), `None`, and empty collections like `[]` and `{}`. Everything else is **truthy**.

```python
name = ""
if name:
    print("Hello", name)
else:
    print("Name is empty")
```

Use truthiness for "is there anything?" checks. For numbers, an explicit comparison (`if count > 0:`) is usually clearer than `if count:`.

```quiz id=py-if-q2 type=multiple skill=py-control
? Which values are falsy? Select all that apply.
+ `0`
+ `""`
- `"0"`
- `[0]`
+ `None`
> `"0"` is a non-empty string and `[0]` a non-empty list, so both are truthy.
```

## Conditional expressions

For simple either/or values there is a one-line form: `value_if_true if condition else value_if_false`.

```python
stock = 0
label = "In stock" if stock > 0 else "Sold out"
print(label)
```

```quiz id=py-if-q3 type=single skill=py-control
? For `n = 0`, which branch runs?
~~~
if n > 0:
    print("positive")
elif n < 0:
    print("negative")
~~~
- "positive"
- "negative"
+ Neither — nothing is printed
> No condition is true and there is no `else`, so no block runs. If you need to handle zero, add an `else` or a third condition.
```

> [!PRACTICE] Where conditionals show up
> Input validation ("is the age between 0 and 130?"), feature flags, pricing rules, game logic, and access control are all chains of conditions. Keep each condition simple, put the most specific cases first, and end with an `else` that handles "everything else" explicitly.

```exercise
py-ex-leap-year
```

> [!SUMMARY]
> - `if condition:` followed by an indented block runs the block only when the condition is truthy.
> - In an `if`/`elif`/`else` chain, only the first true branch runs — order the conditions carefully.
> - Falsy values: `False`, `0`, `""`, `None`, empty collections.
> - `a if condition else b` chooses between two values in one expression.
