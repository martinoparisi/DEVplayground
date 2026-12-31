## Strings are sequences

A string is a sequence of characters, so everything you learned about indexing and slicing lists applies:

```python
word = "Playground"
print(word[0], word[-1], len(word))
print(word[:4], word[4:])
print(word[::-1])
for ch in "abc":
    print(ch.upper(), end="")
print()
```

`word[::-1]` reverses a string — a step of -1 walks backwards.

## Strings are immutable

Unlike lists, strings cannot be changed in place. Every "modifying" method returns a **new** string and leaves the original untouched:

```python
name = "ada"
name.upper()
print(name)
name = name.upper()
print(name)
```

> [!MISTAKE] Calling a method and ignoring the result
> `text.strip()` on its own line does nothing useful. Assign it: `text = text.strip()`.

```python error
city = "rome"
city[0] = "R"
```

## The essential methods

| Method | Does | Example → result |
|--------|------|------------------|
| `strip()` | Remove surrounding whitespace | `"  hi \n".strip()` → `"hi"` |
| `lower()` / `upper()` / `title()` | Change case | `"ada lovelace".title()` → `"Ada Lovelace"` |
| `split(sep)` | Break into a list | `"a,b,c".split(",")` → `["a", "b", "c"]` |
| `sep.join(list)` | Glue a list of strings | `"-".join(["a", "b"])` → `"a-b"` |
| `replace(old, new)` | Substitute | `"1,5".replace(",", ".")` → `"1.5"` |
| `startswith` / `endswith` | Test edges | `"photo.jpg".endswith(".jpg")` → `True` |
| `find(sub)` | Position or -1 | `"banana".find("na")` → `2` |
| `count(sub)` | Occurrences | `"banana".count("a")` → `3` |
| `isdigit()` / `isalpha()` | Character checks | `"42".isdigit()` → `True` |

Methods can be **chained**, because each returns a string:

```python
raw = "   Ada LOVELACE, Mathematician  "
clean = raw.strip().lower().replace(",", "")
print(clean)
print(clean.split())
print(" ".join(word.capitalize() for word in clean.split()))
```

```quiz id=py-str-q1 type=predict skill=py-strings
? What does this print?
~~~
s = "  Hello, World  "
t = s.strip().replace("World", "Python")
print(t, len(s), len(t))
~~~
= Hello, Python 16 13
> `s` is unchanged (16 characters including spaces); `t` is the stripped, replaced copy.
```

## Normalising text before comparing

Users type the same thing in different ways — `"Yes"`, `" yes "`, `"YES"`. Normalise before comparing:

```python stdin="  YES "
answer = input("Continue? ").strip().lower()
if answer in ("y", "yes"):
    print("Continuing")
else:
    print("Stopped")
```

## Building strings efficiently

Joining a list with `join` is clearer and faster than adding strings in a loop:

```python
parts = []
for n in range(1, 6):
    parts.append(str(n * n))
print(", ".join(parts))
```

```quiz id=py-str-q2 type=single skill=py-strings
? What is `"2026-11-22".split("-")`?
- `["2026", "-", "11", "-", "22"]`
+ `["2026", "11", "22"]`
- `[2026, 11, 22]`
- `"2026 11 22"`
> `split` removes the separator and returns a list of **strings**; convert them with `int()` if you need numbers.
```

```quiz id=py-str-q3 type=fill skill=py-strings
? Complete the expression that turns `["a", "b", "c"]` into `"a+b+c"`: `"+".____(letters)`
= join
== .join
> `join` is called on the separator and receives the list.
```

```exercise
py-ex-palindrome
```

> [!SUMMARY]
> - Strings support indexing, slicing (`s[::-1]` reverses) and iteration.
> - Strings are immutable: methods return new strings — reassign the result.
> - `strip`, `lower`, `split`, `join`, `replace`, `find`, `startswith` cover most text work.
> - Normalise user input (`strip().lower()`) before comparing.
