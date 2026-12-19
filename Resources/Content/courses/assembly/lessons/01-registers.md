## Below C

A compiler turns C into **machine instructions**. Assembly language is the human-readable form of those instructions. Learning it explains what pointers really are, why some code is fast, and what a crash report means. These lessons use **AArch64** (also called arm64), the instruction set of Apple Silicon Macs and most phones.

## Registers

The CPU computes on **registers**: tiny, very fast storage slots inside the processor.

| Register | Use |
|----------|-----|
| `x0`–`x7` | function arguments and return value (`x0`) |
| `x8`–`x15` | temporaries ("scratch"), may be destroyed by calls |
| `x19`–`x28` | must be preserved by any function that uses them |
| `x29` (fp), `x30` (lr) | frame pointer and link (return address) |
| `sp` | stack pointer |

Each `x` register holds 64 bits; `w0` is the lower 32 bits of `x0`.

## Your first instructions

Instructions have the form `op destination, source1, source2`. This program computes `(7 + 5) * 3 - 4` and prints it with the C library's `printf`:

```asm
.globl _main
.p2align 2
_main:
    stp x29, x30, [sp, #-16]!   // save frame pointer and return address
    mov x29, sp

    mov x8, #7                  // x8 = 7
    add x8, x8, #5              // x8 = 12
    mov x9, #3
    mul x8, x8, x9              // x8 = 36 (mul only takes registers)
    sub x8, x8, #4              // x8 = 32

    sub sp, sp, #16             // room for printf's extra argument
    str x8, [sp]                // Apple arm64: variadic arguments go on the stack
    adrp x0, fmt@PAGE           // x0 = address of the format string
    add x0, x0, fmt@PAGEOFF
    bl _printf
    add sp, sp, #16

    mov w0, #0                  // return 0
    ldp x29, x30, [sp], #16
    ret

.data
fmt: .asciz "result = %ld\n"
```

- `mov` copies a value; `#7` is an **immediate** (a constant inside the instruction).
- `add`/`sub` accept an immediate as the last operand; `mul` needs registers.
- `adrp` + `add …@PAGEOFF` builds the address of a label in two steps, because one instruction can't hold a full 64-bit address.
- On macOS, C functions get a leading underscore: `main` is `_main`, `printf` is `_printf`.

> [!NOTE] The printf boilerplate
> Every example uses the same pattern to print: reserve 16 bytes on the stack, store the value at `[sp]`, put the format string in `x0`, `bl _printf`, then release the 16 bytes.

```quiz id=asm-reg-q1 type=single skill=asm-registers
? After `mov x1, #10` and `sub x2, x1, #3`, what is in `x2`?
+ 7
- 13
- 10
- 3
> `sub x2, x1, #3` computes x1 − 3 and stores it in x2; x1 is unchanged.
```

```quiz id=asm-reg-q2 type=truefalse skill=asm-registers
? Writing to `w0` only changes the lower 32 bits and keeps the upper 32 bits of `x0`.
= false
> Writing a `w` register zeroes the upper 32 bits of the corresponding `x` register.
```

```exercise
asm-ex-arith
```

> [!SUMMARY]
> - Registers hold the values the CPU works on: x0–x30 plus sp.
> - `mov`, `add`, `sub`, `mul` compute; immediates are written `#n`.
> - Calling `printf` on Apple arm64 puts variadic arguments on the stack.
