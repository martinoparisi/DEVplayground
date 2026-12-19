---
id: rust-ex-fizzbuzz
title: FizzBuzz come espressione
---
## Description
Scrivi `fn fizzbuzz(n: u32) -> String` che restituisca `"Fizz"` per i multipli di 3, `"Buzz"` per i multipli di 5, `"FizzBuzz"` per i multipli di entrambi, e il numero stesso negli altri casi. I test la chiamano dal proprio `main`.

## Objective
Usare `if`/`else` (o `match`) come espressione e convertire numeri in stringhe.

## Explanation
Fare match sulla tupla dei resti elenca esplicitamente i quattro casi nell'ordine di priorità giusto; il compilatore verifica che il match sia esaustivo.

## Hints
1. Verifica la divisibilità con `n % 3 == 0`.
2. Testa per primo il caso «entrambi».
3. `"Fizz".to_string()` trasforma una stringa letterale in una `String` posseduta.

## Test names
- I primi quindici
- Numeri grandi
