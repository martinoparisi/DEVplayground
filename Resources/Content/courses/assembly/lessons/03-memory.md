## Load–store architecture

AArch64 can only compute on registers. To work with memory you **load** a value into a register (`ldr`), compute, and **store** it back (`str`). Addresses are formed from a base register plus an offset:

| Form | Address used | Base register afterwards |
|------|-------------|--------------------------|
| `ldr x0, [x1]` | x1 | unchanged |
| `ldr x0, [x1, #8]` | x1 + 8 | unchanged |
| `ldr x0, [x1, x2, lsl #3]` | x1 + x2 × 8 | unchanged |
| `ldr x0, [x1], #8` | x1 (post-index) | x1 + 8 |
| `ldr x0, [x1, #8]!` | x1 + 8 (pre-index) | x1 + 8 |

`ldr`/`str` move 8 bytes with `x` registers and 4 with `w` registers; `ldrb`/`strb` move a single byte.

## Arrays

An array of `long` values is a block of consecutive 8-byte slots. Element `i` lives at `base + i * 8` — exactly what `[x1, x2, lsl #3]` computes. This program finds the largest element of an array stored in the data section:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp

    adrp x10, values@PAGE
    add x10, x10, values@PAGEOFF   // x10 = &values[0]
    mov x11, #6                    // element count
    ldr x8, [x10]                  // best = values[0]
    mov x9, #1                     // i = 1
loop:
    cmp x9, x11
    b.ge done
    ldr x12, [x10, x9, lsl #3]     // x12 = values[i]
    cmp x12, x8
    csel x8, x12, x8, gt           // best = max(best, values[i])
    add x9, x9, #1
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
.p2align 3
values: .quad 12, -4, 99, 7, 42, 5
fmt:    .asciz "max = %ld\n"
```

- `.quad` reserves 8-byte integers; `.asciz` a zero-terminated string; `.p2align 3` aligns to 8 bytes.
- The data section is writable: `str` into `values` would change the array.

## Strings are bytes

A C string is a sequence of bytes ending with 0. Counting its length is a loop over `ldrb` until the zero byte:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    adrp x9, text@PAGE
    add x9, x9, text@PAGEOFF
    mov x8, #0
count:
    ldrb w10, [x9, x8]       // load one byte
    cbz w10, finished        // stop at the terminating zero
    add x8, x8, #1
    b count
finished:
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
text: .asciz "assembly"
fmt:  .asciz "length = %ld\n"
```

That is exactly what C's `strlen` does.

```quiz id=asm-mem-q1 type=single skill=asm-memory
? `x1` holds the address of a `long` array. Which instruction loads element 3?
+ `ldr x0, [x1, #24]`
- `ldr x0, [x1, #3]`
- `ldrb x0, [x1, #3]`
- `mov x0, [x1, #24]`
> Each `long` is 8 bytes, so element 3 starts 24 bytes after the base.
```

```quiz id=asm-mem-q2 type=truefalse skill=asm-memory
? After `ldr x0, [x1], #8`, register x1 has increased by 8.
= true
> Post-indexed addressing uses x1 as the address, then adds the offset to x1.
```

```exercise
asm-ex-sum-array
```

> [!SUMMARY]
> - Memory is accessed only with loads and stores; compute in registers.
> - Element `i` of an 8-byte array is at `base + i << 3`.
> - Strings are zero-terminated byte sequences: read them with `ldrb`.
