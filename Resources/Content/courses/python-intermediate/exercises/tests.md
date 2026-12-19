---
id: py2-ex-tests
title: Tests that catch bugs
kind: write
difficulty: intermediate
runtime: python
lesson: py2-testing
skills: py2-testing
---
## Description
`is_strong(password)` accepts passwords with **at least 8 characters**, a digit, an upper-case letter and a lower-case letter. Write `PasswordTests`, a `unittest.TestCase`, that checks it thoroughly.

The automated check runs your tests twice over: against the correct function (they must all pass) and against five subtly broken versions — missing length check, `> 8` instead of `>= 8`, and each missing character rule. Your tests must **fail** for every broken version. Think about edge cases!

## Objective
Design tests that pass for correct code and catch realistic bugs.

## Checks
- require `assertTrue|assertFalse|assertEqual` Use unittest's assertion methods.

## Starter
```python
import unittest


def is_strong(password):
    """At least 8 characters, with a digit, an upper-case and a lower-case letter."""
    return (
        len(password) >= 8
        and any(c.isdigit() for c in password)
        and any(c.isupper() for c in password)
        and any(c.islower() for c in password)
    )


class PasswordTests(unittest.TestCase):
    def test_placeholder(self):
        self.assertTrue(True)
```

## Solution
```python
import unittest


def is_strong(password):
    """At least 8 characters, with a digit, an upper-case and a lower-case letter."""
    return (
        len(password) >= 8
        and any(c.isdigit() for c in password)
        and any(c.isupper() for c in password)
        and any(c.islower() for c in password)
    )


class PasswordTests(unittest.TestCase):
    def test_strong_password(self):
        self.assertTrue(is_strong("Secret123"))

    def test_exactly_eight_characters_is_enough(self):
        self.assertTrue(is_strong("Abcdef12"))

    def test_too_short(self):
        self.assertFalse(is_strong("Ab1defg"))

    def test_needs_a_digit(self):
        self.assertFalse(is_strong("Abcdefgh"))

    def test_needs_uppercase(self):
        self.assertFalse(is_strong("abcdefg1"))

    def test_needs_lowercase(self):
        self.assertFalse(is_strong("ABCDEFG1"))
```

## Explanation
Each rule needs a test that breaks *only* that rule ("Abcdefgh" has everything but a digit), so a missing check makes exactly that test fail. The boundary test with exactly 8 characters is what catches `> 8`: boundaries are where off-by-one bugs live. A strong password test makes sure the tests don't simply reject everything.

## Hints
1. One test with a valid password, and one test per rule where only that rule is broken.
2. Test the boundary: a valid password of exactly 8 characters.
3. Use `assertTrue(is_strong(...))` and `assertFalse(is_strong(...))`.

## Tests
```test name="Your tests catch the bugs"
@@append
import io
import unittest


def check(implementation):
    global is_strong
    original = is_strong
    is_strong = implementation
    try:
        suite = unittest.TestLoader().loadTestsFromTestCase(PasswordTests)
        result = unittest.TextTestRunner(stream=io.StringIO(), verbosity=0).run(suite)
        return result.testsRun > 0 and result.wasSuccessful()
    finally:
        is_strong = original


has = lambda p, test: any(test(c) for c in p)
buggy = {
    "no length check": lambda p: has(p, str.isdigit) and has(p, str.isupper) and has(p, str.islower),
    "off by one": lambda p: len(p) > 8 and has(p, str.isdigit) and has(p, str.isupper) and has(p, str.islower),
    "no digit check": lambda p: len(p) >= 8 and has(p, str.isupper) and has(p, str.islower),
    "no uppercase check": lambda p: len(p) >= 8 and has(p, str.isdigit) and has(p, str.islower),
    "no lowercase check": lambda p: len(p) >= 8 and has(p, str.isdigit) and has(p, str.isupper),
}
print("correct implementation:", "passes" if check(is_strong) else "FAILS")
for name, implementation in buggy.items():
    print(f"{name}:", "caught" if not check(implementation) else "missed")
@@expect
correct implementation: passes
no length check: caught
off by one: caught
no digit check: caught
no uppercase check: caught
no lowercase check: caught
```
