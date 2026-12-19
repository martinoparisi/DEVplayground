## Why automated tests

A test is code that runs your code and checks the result. Once written, it runs in a second — so you can change things confidently and find out immediately when something breaks. Python ships with `unittest`.

## A first test case

Tests are methods whose names start with `test`, inside a class that inherits from `unittest.TestCase`. Assertion methods check results and produce clear messages when they fail:

```python
import unittest

def slug(title):
    return "-".join(title.lower().split())

class SlugTests(unittest.TestCase):
    def test_spaces_become_dashes(self):
        self.assertEqual(slug("Hello World"), "hello-world")

    def test_extra_spaces_are_ignored(self):
        self.assertEqual(slug("  Python   rocks "), "python-rocks")

    def test_empty_title(self):
        self.assertEqual(slug(""), "")

unittest.main(argv=["tests"], exit=False, verbosity=2)
```

`argv` and `exit=False` let `unittest.main` run inside a larger program (like this playground) instead of exiting it. The report goes to standard error; each line shows a test and its outcome.

## Useful assertions

```python
import unittest

class Examples(unittest.TestCase):
    def test_assertions(self):
        self.assertTrue(3 in [1, 2, 3])
        self.assertIn("py", "python")
        self.assertAlmostEqual(0.1 + 0.2, 0.3)
        self.assertIsNone({}.get("missing"))

    def test_errors(self):
        with self.assertRaises(ZeroDivisionError):
            1 / 0
        with self.assertRaises(ValueError) as ctx:
            int("seven")
        self.assertIn("seven", str(ctx.exception))

unittest.main(argv=["tests"], exit=False)
```

`assertAlmostEqual` exists because floating-point arithmetic is approximate: `0.1 + 0.2 == 0.3` is `False`.

## setUp and failing tests

`setUp` runs before **each** test, so every test starts from a fresh state. When a test fails, the report says which one and why:

```python
import unittest

class Cart:
    def __init__(self):
        self.items = {}
    def add(self, name, price, quantity=1):
        self.items[name] = (price, self.items.get(name, (price, 0))[1] + quantity)
    def total(self):
        return sum(price * quantity for price, quantity in self.items.values())

class CartTests(unittest.TestCase):
    def setUp(self):
        self.cart = Cart()

    def test_empty_cart_total_is_zero(self):
        self.assertEqual(self.cart.total(), 0)

    def test_adding_twice_increases_quantity(self):
        self.cart.add("tea", 2.5)
        self.cart.add("tea", 2.5)
        self.assertEqual(self.cart.total(), 5.0)

    def test_deliberately_wrong(self):
        self.cart.add("cake", 4)
        self.assertEqual(self.cart.total(), 5)

result = unittest.main(argv=["tests"], exit=False).result
print("failures:", len(result.failures), "| all passed:", result.wasSuccessful())
```

The third test is wrong on purpose so you can read a failure report.

> [!TIP] What to test
> Test the normal case, the edge cases (empty input, zero, one item, very large values) and the error cases. A good test fails for exactly one reason and has a name that says what it checks.

```quiz id=py2-test-q1 type=single skill=py2-testing
? Which method name will unittest run as a test?
- `check_total`
+ `test_total`
- `totalTest`
- `_test_total`
> unittest collects methods whose names start with `test`.
```

```quiz id=py2-test-q2 type=truefalse skill=py2-testing
? `setUp` runs once before all the tests of a class.
= false
> `setUp` runs before every single test method, giving each test a fresh state. (`setUpClass` runs once per class.)
```

```quiz id=py2-test-q3 type=fill skill=py2-testing
? Complete the assertion that checks `parse("x")` raises `ValueError`: `with self.___(ValueError): parse("x")`
= assertRaises
> `assertRaises` used as a context manager passes only if the block raises that exception.
```

```exercise
py2-ex-tests
```

> [!SUMMARY]
> - Test methods start with `test` inside a `unittest.TestCase` subclass.
> - Use `assertEqual`, `assertIn`, `assertAlmostEqual`, `assertRaises`…
> - `setUp` prepares a fresh state before each test.
> - Cover normal, edge and error cases; one reason to fail per test.
