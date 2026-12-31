## Flags and conditional branches

There is no `if` in assembly. Instead, `cmp a, b` subtracts `b` from `a`, throws the result away and sets four **condition flags** (negative, zero, carry, overflow). A conditional branch `b.<cond> label` then jumps only if the condition holds:

| Branch | Jumps when (after `cmp a, b`) |
|--------|------------------------------|
| `b.eq` / `b.ne` | a == b / a != b |
| `b.lt` / `b.le` | a < b / a <= b (signed) |
| `b.gt` / `b.ge` | a > b / a >= b (signed) |
| `b` | always |

`cbz x0, label` ("compare and branch if zero") and `cbnz` combine a comparison with zero and a branch.

## From C to assembly

This C loop sums the numbers from 1 to 10:

```c norun
long sum = 0;
for (long i = 1; i <= 10; i++) sum += i;
```

The assembly version keeps `i` and `sum` in registers and jumps back to the top while `i <= 10`:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    mov x8, #0          // sum
    mov x9, #1          // i
loop:
    cmp x9, #10
    b.gt done           // if i > 10, leave the loop
    add x8, x8, x9      // sum += i
    add x9, x9, #1      // i++
    b loop
done:
    sub sp, sp, #16
    str x8, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16

    mov w0, #0
    ldp x29, x30, [sp], #16
    ret

.data
fmt: .asciz "sum = %ld\n"
```

## Conditional select

For simple `x = cond ? a : b` expressions, AArch64 avoids branches entirely with `csel`:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x8, #-15
    neg x9, x8                  // x9 = -x8
    cmp x8, #0
    csel x8, x9, x8, lt         // x8 = (x8 < 0) ? x9 : x8   → absolute value
    sub sp, sp, #16
    str x8, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "abs = %ld\n"
```

Branch-free code is often faster because the CPU doesn't have to predict which way a branch goes.

```quiz id=asm-ctl-q1 type=single skill=asm-control
? Which pair implements `if (x0 == 0) goto skip;`?
+ `cbz x0, skip`
- `cmp x0, #0` followed by `b.ne skip`
- `cbnz x0, skip`
- `b.eq x0, skip`
> `cbz` branches when the register is zero; `b.ne` would jump in the opposite case.
```

```quiz id=asm-ctl-q2 type=predict skill=asm-control lang=asm
? What does this program print?
~~~
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x8, #1
    mov x9, #0
again:
    lsl x8, x8, #1
    add x9, x9, #1
    cmp x8, #100
    b.lt again
    sub sp, sp, #16
    str x9, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "%ld\n"
~~~
= 7
> `lsl #1` doubles x8: 2, 4, …, 128. It takes 7 doublings to reach a value ≥ 100.
```

```exercise
asm-ex-max
```

> [!SUMMARY]
> - `cmp` sets flags; `b.eq`, `b.lt`, `b.gt`… branch on them.
> - Loops are labels plus a conditional backward branch.
> - `csel` selects between two registers without branching.
