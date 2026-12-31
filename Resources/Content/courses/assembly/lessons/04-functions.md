## The calling convention

Separately written functions can call each other because they all follow the same rules — the **AAPCS64** calling convention (with small Apple variations):

- Arguments go in `x0`–`x7`; the result comes back in `x0`.
- `bl label` jumps to the function and stores the return address in `x30` (the link register). `ret` jumps back to `x30`.
- `x0`–`x18` may be overwritten by the called function ("caller-saved"). `x19`–`x28` must be restored before returning ("callee-saved").
- `sp` must stay 16-byte aligned.

A **leaf** function (one that calls nothing) can simply compute and `ret`:

```asm
.globl _main
.p2align 2
square:                 // long square(long x)
    mul x0, x0, x0
    ret

_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #12
    bl square           // x0 = 144
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "%ld\n"
```

## Stack frames

A function that calls another one overwrites `x30`, so it must save it first. The standard **prologue** pushes the frame pointer and link register; the **epilogue** restores them:

```asm norun
    stp x29, x30, [sp, #-32]!   // push fp and lr, reserve 32 bytes
    mov x29, sp
    str x19, [sp, #16]          // save a callee-saved register we want to use
    ...
    ldr x19, [sp, #16]
    ldp x29, x30, [sp], #32     // pop and release
    ret
```

Values that must survive a call live in callee-saved registers (`x19`…) or in the stack frame.

## Recursion

With frames, recursion just works. This computes Fibonacci numbers the slow, recursive way:

```asm
.globl _main
.p2align 2
fib:                            // long fib(long n)
    cmp x0, #2
    b.lt base                   // fib(0) = 0, fib(1) = 1
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0                 // keep n
    sub x0, x19, #1
    bl fib
    mov x20, x0                 // keep fib(n-1)
    sub x0, x19, #2
    bl fib
    add x0, x0, x20
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
base:
    ret

_main:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #20
    bl fib
    sub sp, sp, #16
    str x0, [sp]
    adrp x0, fmt@PAGE
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16
    mov w0, #0
    ldp x29, x30, [sp], #16
    ret
.data
fmt: .asciz "fib(20) = %ld\n"
```

```quiz id=asm-fn-q1 type=multiple skill=asm-functions
? Which statements about the arm64 calling convention are true?
+ The first argument is passed in x0
+ A function that calls another must save x30 before the call
- A called function must preserve x0–x7
+ `ret` returns to the address stored in x30
> x0–x7 are argument/result registers and may be overwritten; x19–x28 must be preserved.
```

```quiz id=asm-fn-q2 type=single skill=asm-functions
? Why does `fib` save `x19` and `x20` before using them?
+ They are callee-saved: its caller may rely on their values being unchanged
- They are the only registers that survive `bl`
- printf requires them
> Callee-saved registers keep their value across calls, so a function using them must restore them.
```

```exercise
asm-ex-factorial
```

> [!SUMMARY]
> - Arguments in x0–x7, result in x0, return address in x30.
> - Non-leaf functions save fp/lr in a prologue and restore them in the epilogue.
> - Keep values across calls in callee-saved registers (x19–x28) or on the stack.
