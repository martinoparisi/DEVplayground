---
id: asm-ex-max
title: Maximum of three
kind: write
difficulty: intermediate
runtime: asm
lesson: asm-control
skills: asm-control
---
## Description
Write `_max3` returning the largest of three **signed** numbers passed in `x0`, `x1` and `x2`.

## Objective
Compare with `cmp` and choose with branches or `csel`.

## Starter
```asm
.globl _max3
.p2align 2
_max3:
    ret
```

## Solution
```asm
.globl _max3
.p2align 2
_max3:
    cmp x1, x0
    csel x0, x1, x0, gt     // x0 = max(x0, x1)
    cmp x2, x0
    csel x0, x2, x0, gt     // x0 = max(x0, x2)
    ret
```

## Explanation
Two compare-and-select steps keep the running maximum in x0 without any branch. `gt` is the signed "greater than" condition, so negative numbers compare correctly.

## Hints
1. Keep the best value so far in x0.
2. `cmp x1, x0` then `csel x0, x1, x0, gt`.
3. Repeat for x2. Use signed conditions (`gt`, not `hi`).

## Tests
```test name="Max in the middle"
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #3
    mov x1, #17
    mov x2, #-2
    bl _max3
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
17
```
```test name="All negative" hidden
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #-9
    mov x1, #-30
    mov x2, #-4
    bl _max3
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
