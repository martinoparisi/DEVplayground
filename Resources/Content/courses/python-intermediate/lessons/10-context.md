## Guaranteed clean-up with with

Some resources must be released no matter what: files closed, locks released, connections returned. A `with` block guarantees it — the clean-up runs when the block ends normally **and** when an exception escapes:

```python
from pathlib import Path

Path("log.txt").write_text("hello\n", encoding="utf-8")
try:
    with open("log.txt", encoding="utf-8") as f:
        print(f.readline().strip())
        raise RuntimeError("something broke")
except RuntimeError as err:
    print("caught:", err)
print("closed:", f.closed)
```

## Writing a context manager

Any object with `__enter__` and `__exit__` works with `with`. The quickest way to write one is `contextlib.contextmanager`: everything before `yield` is the set-up, everything after it (in a `finally`) is the clean-up.

```python
from contextlib import contextmanager
import time

@contextmanager
def timer(label):
    start = time.perf_counter()
    try:
        yield
    finally:
        elapsed = time.perf_counter() - start
        print(f"{label}: {'fast' if elapsed < 1 else 'slow'}")

with timer("sum"):
    total = sum(range(100_000))
print(total)
```

The value after `yield` (if any) is what `as` receives:

```python
from contextlib import contextmanager

@contextmanager
def indented(lines, prefix="  "):
    buffer = []
    yield buffer
    lines.extend(prefix + line for line in buffer)

output = ["Report:"]
with indented(output) as section:
    section.append("item one")
    section.append("item two")
print("\n".join(output))
```

```quiz id=py2-ctx-q1 type=predict skill=py2-robust
? What does this print?
~~~
from contextlib import contextmanager

@contextmanager
def tag(name):
    print(f"<{name}>", end="")
    yield
    print(f"</{name}>", end="")

with tag("b"):
    print("bold", end="")
print()
~~~
= <b>bold</b>
> The code before `yield` runs on entering the block, the body prints, then the code after `yield` runs on exit.
```

## Your own exceptions

Built-in exceptions describe generic problems. For your program's own failures, define classes that inherit from `Exception` — ideally one base class per package, so callers can catch all of them at once:

```python
class AppError(Exception):
    """Base class for this app's errors."""

class ConfigError(AppError):
    pass

class PaymentError(AppError):
    def __init__(self, amount, reason):
        super().__init__(f"payment of {amount} failed: {reason}")
        self.amount = amount

for error in [ConfigError("missing API key"), PaymentError(9.99, "card expired")]:
    try:
        raise error
    except AppError as err:
        print(type(err).__name__, "-", err)
```

## Chaining with raise … from

When you catch a low-level error and raise a more meaningful one, keep the original as the **cause** with `from`. The traceback then shows both:

```python
import json

class ConfigError(Exception):
    pass

def load_config(text):
    try:
        return json.loads(text)
    except json.JSONDecodeError as err:
        raise ConfigError("the settings file is not valid JSON") from err

try:
    load_config("{oops}")
except ConfigError as err:
    print(err)
    print("caused by:", type(err.__cause__).__name__)
```

> [!MISTAKE] Swallowing errors
> `except Exception: pass` hides bugs. Catch the specific exceptions you can handle, and let the others propagate.

```quiz id=py2-ctx-q2 type=truefalse skill=py2-robust
? If an exception is raised inside a `with open(...)` block, the file stays open.
= false
> The file's `__exit__` runs during the exception, so it is closed before the exception continues upwards.
```

```quiz id=py2-ctx-q3 type=single skill=py2-robust
? Why give your errors a common base class like `AppError`?
- It makes them faster to raise
+ Callers can handle every error of your app with one `except AppError`
- Python requires it for custom exceptions
- It prevents the traceback from being printed
> A hierarchy lets callers choose: catch one specific error, or all of the app's errors at once.
```

```exercise
py2-ex-transaction
```

> [!SUMMARY]
> - `with` guarantees clean-up, even when exceptions happen.
> - `@contextmanager`: set-up before `yield`, clean-up after it (in `finally` when it must always run).
> - Define an exception hierarchy rooted in one base class.
> - `raise NewError(...) from err` keeps the original error as the cause.
