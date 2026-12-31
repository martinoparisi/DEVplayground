## Perché i test automatici

Un test è codice che esegue il tuo codice e ne controlla il risultato. Una volta scritto, gira in un secondo — così puoi cambiare le cose con sicurezza e scoprire subito quando qualcosa si rompe. Python include `unittest`.

## Un primo caso di test

I test sono metodi il cui nome inizia con `test`, dentro una classe che eredita da `unittest.TestCase`. I metodi di asserzione controllano i risultati e producono messaggi chiari quando falliscono:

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

`argv` ed `exit=False` permettono a `unittest.main` di girare dentro un programma più grande (come questo playground) invece di terminarlo. Il report va sullo standard error; ogni riga mostra un test e il suo esito.

## Asserzioni utili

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

`assertAlmostEqual` esiste perché l'aritmetica in virgola mobile è approssimata: `0.1 + 0.2 == 0.3` è `False`.

## setUp e test che falliscono

`setUp` viene eseguito prima di **ogni** test, così ogni test parte da uno stato pulito. Quando un test fallisce, il report dice quale e perché:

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

Il terzo test è sbagliato apposta, così puoi leggere un report di fallimento.

> [!TIP] Che cosa testare
> Testa il caso normale, i casi limite (input vuoto, zero, un solo elemento, valori molto grandi) e i casi d'errore. Un buon test fallisce per un solo motivo e ha un nome che dice cosa controlla.

```quiz id=py2-test-q1 type=single skill=py2-testing
? Quale nome di metodo verrà eseguito da unittest come test?
- `check_total`
+ `test_total`
- `totalTest`
- `_test_total`
> unittest raccoglie i metodi il cui nome inizia con `test`.
```

```quiz id=py2-test-q2 type=truefalse skill=py2-testing
? `setUp` viene eseguito una volta prima di tutti i test di una classe.
= false
> `setUp` viene eseguito prima di ogni singolo metodo di test, dando a ciascuno uno stato pulito. (`setUpClass` viene eseguito una volta per classe.)
```

```quiz id=py2-test-q3 type=fill skill=py2-testing
? Completa l'asserzione che verifica che `parse("x")` sollevi `ValueError`: `with self.___(ValueError): parse("x")`
= assertRaises
> `assertRaises` usato come context manager passa solo se il blocco solleva quell'eccezione.
```

```exercise
py2-ex-tests
```

> [!SUMMARY]
> - I metodi di test iniziano con `test` dentro una sottoclasse di `unittest.TestCase`.
> - Usa `assertEqual`, `assertIn`, `assertAlmostEqual`, `assertRaises`…
> - `setUp` prepara uno stato pulito prima di ogni test.
> - Copri casi normali, limite e d'errore; un solo motivo di fallimento per test.
