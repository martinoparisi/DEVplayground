## Giving values a name

Programs need to remember things: a user's name, a running total, the current score. A **variable** is a name that refers to a value. You create one with an **assignment**:

```python
name = "Martino"
age = 19

print(name)
print(age)
```

Read `=` as "*is bound to*" or "*now refers to*", not as "equals" in the mathematical sense. The line `age = 19` means: evaluate the right side (`19`), then make the name `age` refer to that value.

> [!DEFINITION] Assignment
> `name = expression` evaluates the expression on the **right**, then binds the name on the **left** to the resulting value. If the name already existed, it now refers to the new value.

## Reassignment

A variable can be bound to a new value at any time. The old value is not "inside" the variable any more:

```python
score = 10
print(score)
score = 25
print(score)
```

Because the right side is evaluated first, a variable can appear on both sides. This is how you update a value based on its current one:

```python
lives = 3
lives = lives - 1
print(lives)
```

Python computes `lives - 1` using the *current* value (`3`), gets `2`, and rebinds `lives` to `2`.

```quiz id=py-var-q1 type=predict skill=py-variables
? Trace the program and type its output.
~~~
x = 5
y = x
x = x + 2
print(x, y)
~~~
= 7 5
> `y = x` binds `y` to the value 5. Rebinding `x` later does not affect `y`: numbers are values, not links between variables.
```

## Using a variable before it exists

Statements run in order, so a name must be assigned before it is read:

```python error
print(total)
total = 100
```

This fails with `NameError: name 'total' is not defined`, because on line 1 the assignment on line 2 has not happened yet.

## Naming rules and conventions

Names may contain letters, digits and underscores, and cannot start with a digit. They are case-sensitive (`Age` and `age` are different). Some words are reserved by Python and cannot be used as names, such as `if`, `for`, `class`, `def` and `True`.

| Name | Valid? | Why |
|------|--------|-----|
| `user_name` | Yes | Letters and underscore |
| `total2` | Yes | Digits allowed after the first character |
| `2nd_place` | No | Starts with a digit |
| `first-name` | No | `-` is the minus operator |
| `class` | No | Reserved keyword |

By convention (PEP 8), Python variables use **snake_case**: lowercase words joined by underscores, like `max_speed` or `items_in_cart`. Choose names that say what the value *means*: `seconds_left` is much clearer than `s` or `x2`.

> [!TIP] Name for the reader
> You will read your code far more often than you write it. A good name removes the need for a comment.

## Assigning several names at once

Python lets you assign multiple names in one line. This also gives a clean way to **swap** two values without a temporary variable:

```python
width, height = 1920, 1080
print(width, height)

a, b = "left", "right"
a, b = b, a
print(a, b)
```

The right side `b, a` is fully evaluated first (producing `"right", "left"`), and only then are the names on the left rebound.

```quiz id=py-var-q2 type=single skill=py-variables
? Which name follows Python's naming conventions for a variable holding the number of unread messages?
- `UnreadMessages`
+ `unread_messages`
- `unread-messages`
- `um`
> Variables use snake_case. `-` is not allowed in names, CapitalizedWords are reserved by convention for class names, and `um` hides the meaning.
```

> [!MISTAKE] Swapping with two separate assignments
> `a = b` followed by `b = a` does **not** swap: after the first line both names refer to `b`'s value, so the original value of `a` is lost. Use `a, b = b, a`.

```exercise
py-ex-swap
```

```quiz id=py-var-q3 type=predict skill=py-variables
? What does this print?
~~~
count = 1
count = count * 3
count = count + count
print(count)
~~~
= 6
> 1 × 3 = 3, then 3 + 3 = 6. Each line uses the value produced by the line before.
```

> [!SUMMARY]
> - `name = value` binds a name to a value; the right side is evaluated first.
> - Reassigning a name makes it refer to a new value; other names are unaffected.
> - Use descriptive snake_case names; names can't start with a digit or be keywords.
> - `a, b = b, a` swaps two values.
