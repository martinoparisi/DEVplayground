---
id: asm-ex-factorial
title: Fattoriale ricorsivo
---
## Description
Scrivi una `_fact` **ricorsiva** che restituisca `n!` per `n` in `x0` (con `0! = 1`). Deve chiamare se stessa con `bl _fact`, quindi ha bisogno di uno stack frame corretto.

## Objective
Salvare il link register e un registro callee-saved attraverso una chiamata ricorsiva.

## Explanation
Il caso base torna subito senza frame. Il caso ricorsivo salva fp/lr (perché `bl` sovrascrive x30) e x19 (callee-saved, usato per conservare `n` durante la chiamata), poi li ripristina prima di `ret`.

## Hints
1. Gestisci prima `n <= 1`: restituisci 1.
2. Prologo: `stp x29, x30, [sp, #-32]!` e salva x19 in `[sp, #16]`.
3. Tieni `n` in x19, chiama `_fact(n - 1)`, moltiplica, poi ripristina e fai `ret`.

## Test names
- Valori piccoli
- 20!
