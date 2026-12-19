---
id: py-ex-is-prime
title: È primo?
---
## Description
Scrivi una funzione `is_prime(n)` che **restituisca** `True` se `n` è un numero primo e `False` altrimenti.

Un numero primo è un intero maggiore di 1 i cui unici divisori sono 1 e sé stesso. I numeri sotto 2 (compresi 0 e i negativi) non sono primi.

I test chiamano direttamente la tua funzione: non leggere input e non stampare al suo interno.

## Objective
Scrivere una funzione che restituisce un booleano ed esce in anticipo.

## Explanation
Ogni divisore più grande di √n farebbe coppia con uno più piccolo di √n, quindi basta controllare finché `divisor * divisor <= n`. Restituire `False` appena si trova un divisore ferma subito il ciclo.

## Hints
1. Gestisci prima i casi speciali: tutto ciò che è sotto 2 non è primo.
2. Prova ogni possibile divisore da 2 in su; se `n % d == 0`, `n` non è primo.
3. Basta provare i divisori finché `d * d <= n`. Se nessuno divide `n`, restituisci `True` dopo il ciclo.

## Test names
- Due è primo
- Primi sotto il 20
- Sotto il due
- Numeri più grandi
