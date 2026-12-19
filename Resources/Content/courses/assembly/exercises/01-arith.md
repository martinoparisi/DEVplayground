---
id: asm-ex-arith
title: A small formula
kind: write
difficulty: beginner
runtime: asm
lesson: asm-registers
skills: asm-registers
---
## Description
Write a function `_formula` that receives `a` in `x0` and `b` in `x1` and returns `(a + b) * 3 - a` in `x0`. Don't write `_main`: each test adds its own `_main` that calls `_formula` and prints the result.

## Objective
Use add, mul and sub on registers and return with `ret`.

## Starter
```asm
.globl _formula
.p2align 2
_formula:
    mov x0, #0
    ret
```

## Solution
```asm
.globl _formula
.p2align 2
_formula:
    add x2, x0, x1      // a + b
    mov x3, #3
    mul x2, x2, x3      // (a + b) * 3
    sub x0, x2, x0      // - a
    ret
```

## Explanation
Temporary registers (x2, x3) hold intermediate values so the original `a` in x0 is still available for the final subtraction. The result must end up in x0.

## Hints
1. Compute `a + b` into a temporary register such as x2.
2. `mul` needs both operands in registers: put 3 in x3 first.
3. Subtract x0 from the product and store the result in x0.

## Tests
```test name="Positive numbers"
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #4
    mov x1, #6
    bl _formula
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
26
```
```test name="Negative numbers" hidden
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #-5
    mov x1, #2
    bl _formula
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
-4
```
