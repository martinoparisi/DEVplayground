---
id: py-ex-palindrome
title: Palindrome checker
kind: write
difficulty: intermediate
runtime: python
lesson: py-strings
skills: py-strings, py-functions
---
## Description
Write `is_palindrome(text)` that returns `True` if the text reads the same forwards and backwards **ignoring case, spaces and punctuation** (keep only letters and digits).

`"A man, a plan, a canal: Panama"` is a palindrome; `"Dev Playground"` is not. An empty string counts as a palindrome.

## Objective
Normalise text and compare it with its reverse.

## Starter
```python
def is_palindrome(text):
    # Keep only letters and digits, lowercase them, compare with the reverse.
    return False
```

## Solution
```python
def is_palindrome(text):
    cleaned = "".join(ch.lower() for ch in text if ch.isalnum())
    return cleaned == cleaned[::-1]
```

## Explanation
`isalnum()` keeps letters and digits; joining them with `""` builds the normalised string. `[::-1]` reverses it.

## Hints
1. First build a cleaned string containing only letters and digits, all lowercase.
2. `ch.isalnum()` tells you whether a character is a letter or digit.
3. A string is a palindrome when `s == s[::-1]`.

## Tests
```test name="Classic sentence"
@@append
print(is_palindrome("A man, a plan, a canal: Panama"))
@@expect
True
```
```test name="Not a palindrome"
@@append
print(is_palindrome("Dev Playground"))
@@expect
False
```
```test name="Edge cases"
@@append
print(is_palindrome(""), is_palindrome("No 'x' in Nixon"), is_palindrome("ab"))
@@expect
True True False
```
