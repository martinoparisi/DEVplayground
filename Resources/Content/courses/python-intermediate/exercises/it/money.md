---
id: py2-ex-money
title: Un tipo Money immutabile
---
## Description
Trasforma `Money` in una dataclass **frozen** con `cents: int` e `currency: str = "EUR"`:

- `__post_init__` solleva `ValueError("invalid currency: …")` a meno che la valuta non sia esattamente tre lettere maiuscole;
- `a + b` restituisce un nuovo `Money`; valute diverse sollevano `ValueError("currency mismatch")`;
- `str(Money(1250))` è `12.50 EUR` (gli importi non sono mai negativi);
- `split(parts)` divide l'importo in `parts` importi che sommano esattamente al totale, dando i centesimi avanzati ai primi: `Money(1000).split(3)` → `3.34`, `3.33`, `3.33`.

Le istanze devono essere hashable (usabili come chiavi di dizionario).

## Objective
Modellare un oggetto valore con una dataclass frozen e la validazione.

## Explanation
Memorizzare i centesimi come intero evita del tutto gli errori di arrotondamento della virgola mobile. `frozen=True` fa sì che ogni operazione restituisca un nuovo valore e dà alla classe un hash, così importi uguali funzionano come chiavi di dizionario. `divmod` dà la quota di base e i centesimi avanzati, che vengono distribuiti uno alla volta così non si perde nulla.

## Hints
1. `@dataclass(frozen=True)` e un `__post_init__` che controlla `len(...) == 3`, `isalpha()` e `isupper()`.
2. `__str__`: `f"{self.cents // 100}.{self.cents % 100:02d} {self.currency}"`.
3. `base, extra = divmod(self.cents, parts)`; le prime `extra` parti ricevono un centesimo in più.

## Test names
- Somma e hash
- Divisione esatta
- Validazione e immutabilità
