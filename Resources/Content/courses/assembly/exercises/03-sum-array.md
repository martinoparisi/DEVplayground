---
id: asm-ex-sum-array
title: Sum of an array
kind: write
difficulty: intermediate
runtime: asm
lesson: asm-memory
skills: asm-memory, asm-control
---
## Description
Write `_sum` with the C signature `long sum(const long *values, long count)`: `x0` is the address of the first element, `x1` the number of elements. Return the sum (0 for an empty array).

## Objective
Loop over memory with `ldr` and an index or post-increment.

## Starter
```asm
.globl _sum
.p2align 2
_sum:
    ldr x0, [x0]
    ret
```

## Solution
```asm
.globl _sum
.p2align 2
_sum:
    mov x2, #0              // total
    cbz x1, done
loop:
    ldr x3, [x0], #8        // x3 = *values++
    add x2, x2, x3
    subs x1, x1, #1         // count-- and set flags
    b.ne loop
done:
    mov x0, x2
    ret
```

## Explanation
Post-indexed `ldr x3, [x0], #8` reads the current element and advances the pointer in one instruction. `subs` decrements the counter and sets the flags, so `b.ne` loops until it reaches zero. `cbz` handles the empty array.

## Hints
1. Keep the running total in a scratch register (x2), starting at 0.
2. `ldr x3, [x0], #8` loads and moves to the next element.
3. Decrement the count with `subs` and loop while it isn't zero; return the total in x0.

## Tests
```test name="Five numbers"
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    adrp x0, dpvalues@PAGE
    add x0, x0, dpvalues@PAGEOFF
    mov x1, #5
    bl _sum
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
.p2align 3
dpvalues: .quad 10, -3, 25, 8, 0
@@expect
40
```
```test name="Empty array" hidden
@@append
.text
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    adrp x0, dpvalues@PAGE
    add x0, x0, dpvalues@PAGEOFF
    mov x1, #0
    bl _sum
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
.p2align 3
dpvalues: .quad 99
@@expect
0
```
