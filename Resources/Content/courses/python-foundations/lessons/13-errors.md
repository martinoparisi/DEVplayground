## Reading a traceback

When an error escapes, Python prints a **traceback**: the chain of calls that led to it. Read it **from the bottom up** — the last line says *what* went wrong, the lines above say *where*:

```python error
def average(values):
    return sum(values) / len(values)

def report(scores):
    print("Average:", average(scores))

report([])
```

The last line, `ZeroDivisionError: division by zero`, is the error type and message. Just above it, the frame for `average` shows the exact line. Higher frames show who called it: `report`, called from the module. The fix depends on intent: should an empty list be an error, or should the average be 0?

> [!TIP] Errors are information
> The type name (`ValueError`, `KeyError`, `TypeError`, …) tells you the *category* of problem. Learning the common ones turns most errors into quick fixes.

## Catching exceptions

Some failures are expected: users type letters where you asked for a number, a file is missing, a network request times out. `try`/`except` lets the program handle them instead of crashing:

```python stdin="twelve"
text = input("Quantity: ")
try:
    quantity = int(text)
    print("Ordered", quantity)
except ValueError:
    print(f"'{text}' is not a whole number")
```

If anything in the `try` block raises a `ValueError`, Python jumps to the matching `except` block and continues after it. Code after the failing line inside `try` is skipped.

You can handle different errors differently, and use `else` (runs when no exception happened) and `finally` (always runs — for cleanup):

```python
def safe_divide(a, b):
    try:
        result = a / b
    except ZeroDivisionError:
        return None
    except TypeError:
        return "numbers only"
    else:
        return round(result, 2)
    finally:
        print(f"tried {a!r} / {b!r}")

print(safe_divide(7, 2))
print(safe_divide(7, 0))
print(safe_divide("7", 2))
```

> [!MISTAKE] Catching everything
> `except:` or `except Exception:` around a big block hides bugs: a typo raising `NameError` would be silently swallowed. Catch the **specific** exceptions you expect, around the **smallest** piece of code that can raise them.

```quiz id=py-err-q1 type=predict skill=py-errors
? What does this print?
~~~
values = ["3", "x", "5"]
total = 0
for v in values:
    try:
        total += int(v)
    except ValueError:
        print("skip", v)
print(total)
~~~
= skip x
= 8
> The invalid value is reported and skipped; the loop continues with the next item. 3 + 5 = 8.
```

## Raising exceptions

Your own functions should refuse invalid input loudly rather than return nonsense. `raise` creates an exception:

```python
def set_age(age):
    if not 0 <= age <= 130:
        raise ValueError(f"age must be between 0 and 130, got {age}")
    return age

print(set_age(30))
try:
    set_age(-4)
except ValueError as error:
    print("Rejected:", error)
```

`except ValueError as error` binds the exception object, whose message you can show or log.

## EAFP versus LBYL

Python code often prefers *"easier to ask forgiveness than permission"* (try it, handle the exception) over *"look before you leap"* (check everything first). For example, converting with `int()` inside `try` is simpler and more correct than writing your own "is this a valid integer?" check — which would need to handle signs, spaces and more.

```quiz id=py-err-q2 type=single skill=py-errors
? Reading a traceback, where do you find the type of error?
- The first line
+ The last line
- The line with the deepest indentation
> Tracebacks end with `ErrorType: message`. The lines above trace the calls that led there.
```

```quiz id=py-err-q3 type=multiple skill=py-errors
? Which statements are true? Select all that apply.
+ The `finally` block runs whether or not an exception occurred
- `else` runs only when an exception occurred
+ Code after the failing line inside `try` is skipped
- A bare `except:` is the recommended way to handle input errors
> `else` runs when **no** exception occurred. Bare `except` hides unrelated bugs.
```

```exercise
py-ex-safe-sum
```

> [!SUMMARY]
> - Read tracebacks bottom-up: error type and message last, call chain above.
> - `try`/`except SpecificError` handles expected failures; keep the `try` block small.
> - `else` runs on success, `finally` always runs.
> - `raise ValueError("…")` rejects invalid input from your own functions.
