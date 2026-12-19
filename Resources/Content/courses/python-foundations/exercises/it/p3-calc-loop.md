---
id: py-proj-calc-3
title: "Calcolatrice 3/3: vai avanti fino a quit"
---
## Description
Trasforma la calcolatrice in uno strumento interattivo. Leggi le righe una alla volta e stampa un risultato (o un messaggio di errore) per ciascuna. Quando la riga è `quit`, fermati e stampa un riepilogo con il numero di calcoli **riusciti**:

```text
1 + 1
2 * 3
5 / 0
quit
```
→
```text
2
6
Error: division by zero
Bye. 2 calculations.
```

Usa il singolare per uno: `Bye. 1 calculation.`

## Objective
Scrivere un ciclo principale attorno a funzioni ben testate.

## Explanation
`while True` con `break` su `quit` gestisce un numero di righe non noto. Poiché `evaluate` restituisce una stringa, il ciclo deve solo decidere se è stato un successo. Tenere il ciclo in `main()` riduce il livello principale del file a una riga.

## Hints
1. Racchiudi il passo leggi–valuta–stampa in `while True:` e fai `break` quando la riga è `quit`.
2. Conta i successi: un risultato è riuscito quando non inizia con `"Error"`.
3. Scegli la parola con `"calculation" if successes == 1 else "calculations"`.

## Test names
- Sessione
- Un solo calcolo
- quit immediato
