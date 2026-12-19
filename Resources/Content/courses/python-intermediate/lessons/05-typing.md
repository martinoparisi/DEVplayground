## Hints for people and tools

Type hints document what a function expects and returns. They make code easier to read, and editors and type checkers (like **mypy** or **pyright**) use them to catch mistakes before the program runs.

```python
def area(width: float, height: float) -> float:
    return width * height

def greet(name: str, excited: bool = False) -> str:
    return f"Hello, {name}{'!' if excited else '.'}"

print(area(3, 4.5), greet("Ada", excited=True))
```

## Collections and optional values

Built-in collection types take the type of their contents in square brackets. `X | None` (or `Optional[X]`) says a value may be missing:

```python
def average(scores: list[float]) -> float:
    return sum(scores) / len(scores)

def find_user(users: dict[int, str], user_id: int) -> str | None:
    return users.get(user_id)

ages: dict[str, int] = {"Ada": 36}
pair: tuple[str, int] = ("Grace", 85)
print(average([7.5, 8.0, 9.5]), find_user({1: "Ada"}, 2), ages, pair)
```

When a function returns `str | None`, the caller is reminded to handle the `None` case — exactly the kind of bug type checkers find.

## Hints are not checked at runtime

The interpreter stores the hints but **does not enforce them**:

```python
def double(n: int) -> int:
    return n * 2

print(double("ab"))
print(double.__annotations__)
```

`double("ab")` happily returns `"abab"`. If you need validation at runtime, write the checks yourself (or use a library built for it).

> [!NOTE] Where hints pay off
> Hints shine at boundaries: public functions, data classes, anything other people call. Local variables rarely need them — the type is usually obvious.

```quiz id=py2-typing-q1 type=truefalse skill=py2-typing
? Calling `def f(x: int)` as `f("text")` raises a `TypeError` because of the hint.
= false
> Python ignores hints when running code. Only external tools (type checkers, editors) report the mismatch.
```

```quiz id=py2-typing-q2 type=single skill=py2-typing
? Which annotation fits a function that returns a list of names, or `None` if the file is missing?
- `-> list | str | None`
+ `-> list[str] | None`
- `-> [str] or None`
- `-> list(str) | None`
> `list[str]` is a list whose items are strings; `| None` adds the missing case.
```

```quiz id=py2-typing-q3 type=fill skill=py2-typing
? Complete the hint for a dictionary mapping product names to prices: `prices: dict[str, ___]`
= float
> Keys are `str`, values are `float` numbers.
```

> [!SUMMARY]
> - Annotate parameters with `name: type` and return values with `-> type`.
> - Collections: `list[int]`, `dict[str, float]`, `tuple[str, int]`; missing values: `X | None`.
> - Hints are not enforced at runtime — type checkers and editors use them.
