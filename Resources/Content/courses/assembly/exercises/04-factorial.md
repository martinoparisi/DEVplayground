---
id: asm-ex-factorial
title: Recursive factorial
kind: write
difficulty: advanced
runtime: asm
lesson: asm-functions
skills: asm-functions
---
## Description
Write a **recursive** `_fact` returning `n!` for `n` in `x0` (with `0! = 1`). It must call itself with `bl _fact`, so it needs a proper stack frame.

## Objective
Save the link register and a callee-saved register across a recursive call.

## Starter
```asm
.globl _fact
.p2align 2
_fact:
    mov x0, #1
    ret
```

## Solution
```asm
.globl _fact
.p2align 2
_fact:
    cmp x0, #1
    b.gt recurse
    mov x0, #1
    ret
recurse:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    str x19, [sp, #16]
    mov x19, x0             // keep n
    sub x0, x0, #1
    bl _fact                // x0 = (n-1)!
    mul x0, x0, x19         // n * (n-1)!
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32
    ret
```

## Explanation
The base case returns immediately without a frame. The recursive case saves fp/lr (because `bl` overwrites x30) and x19 (callee-saved, used to keep `n` across the call), then restores them before `ret`.

## Hints
1. Handle `n <= 1` first: return 1.
2. Prologue: `stp x29, x30, [sp, #-32]!` and save x19 at `[sp, #16]`.
3. Keep `n` in x19, call `_fact(n - 1)`, multiply, then restore and `ret`.

## Tests
```test name="Small values"
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #5
    bl _fact
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, dpfmt@PAGE
    add x0, x0, dpfmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov x0, #0
    bl _fact
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, dpfmt@PAGE
    add x0, x0, dpfmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
dpfmt: .asciz "%ld\n"
@@expect
120
1
```
```test name="20!" hidden
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #20
    bl _fact
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, dpfmt@PAGE
    add x0, x0, dpfmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
dpfmt: .asciz "%ld\n"
@@expect
2432902008176640000
```
