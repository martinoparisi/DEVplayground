---
id: go-ex-parallel-sum
title: Somma parallela con le goroutine
---
## Description
Scrivi `func ParallelSum(nums []int, parts int) int` che divida `nums` in `parts` blocchi (l'ultimo può essere più corto), sommi ogni blocco **nella propria goroutine**, invii le somme parziali su un canale e restituisca il totale. `parts` vale almeno 1; con più parti che numeri, alcuni blocchi sono semplicemente vuoti.

## Objective
Avviare goroutine, raccogliere i risultati tramite un canale ed evitare le data race.

## Explanation
Ogni goroutine possiede il proprio blocco e si limita a *inviare* il suo risultato, quindi nessuna variabile viene scritta da due goroutine. La goroutine principale riceve esattamente `parts` valori, il che fa anche aspettare ogni worker. Il codice di partenza ha una data race (molte goroutine che scrivono `total`) e restituisce prima che abbiano finito.

## Hints
1. Crea un canale con buffer `make(chan int, parts)`.
2. Calcola la dimensione dei blocchi con `(len(nums) + parts - 1) / parts` e limita `start`/`end` a `len(nums)`.
3. Ricevi esattamente `parts` volte dal canale e somma i valori.

## Test names
- Divisione uniforme
- Più parti che numeri
