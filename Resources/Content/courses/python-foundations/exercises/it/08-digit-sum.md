---
id: py-ex-digit-sum
title: Somma delle cifre
---
## Description
Completa il programma in modo che stampi la somma delle cifre di un intero non negativo — per `1234` è `1 + 2 + 3 + 4 = 10`.

Completa le due righe segnate `TODO`. Usa l'aritmetica: l'ultima cifra di `n` è `n % 10`, e `n // 10` la toglie.

## Objective
Usare un ciclo `while` la cui condizione viene cambiata dal corpo del ciclo.

## Explanation
Ogni iterazione stacca una cifra: `% 10` la legge, `// 10` la elimina. Quando `n` arriva a 0 non restano cifre e il ciclo termina.

## Hints
1. Quanto fa `1234 % 10`? E `1234 // 10`?
2. Sostituisci il primo `0` con un'espressione che usa `%`, il secondo con una che usa `//`.
3. `last_digit = n % 10` e `n = n // 10`.

## Test names
- 1234
- Una sola cifra
- Zeri in mezzo
- Numero grande
