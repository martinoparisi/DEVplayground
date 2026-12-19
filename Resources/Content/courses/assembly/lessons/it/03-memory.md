## Architettura load–store

AArch64 può calcolare solo sui registri. Per lavorare con la memoria **carichi** un valore in un registro (`ldr`), calcoli, e lo **memorizzi** di nuovo (`str`). Gli indirizzi si formano da un registro base più uno scostamento:

| Forma | Indirizzo usato | Registro base dopo |
|------|-------------|--------------------------|
| `ldr x0, [x1]` | x1 | invariato |
| `ldr x0, [x1, #8]` | x1 + 8 | invariato |
| `ldr x0, [x1, x2, lsl #3]` | x1 + x2 × 8 | invariato |
| `ldr x0, [x1], #8` | x1 (post-indice) | x1 + 8 |
| `ldr x0, [x1, #8]!` | x1 + 8 (pre-indice) | x1 + 8 |

`ldr`/`str` spostano 8 byte con i registri `x` e 4 con i registri `w`; `ldrb`/`strb` spostano un singolo byte.

## Array

Un array di valori `long` è un blocco di spazi consecutivi da 8 byte. L'elemento `i` sta a `base + i * 8` — esattamente ciò che calcola `[x1, x2, lsl #3]`. Questo programma trova l'elemento più grande di un array memorizzato nella sezione dati:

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

- `.quad` riserva interi da 8 byte; `.asciz` una stringa terminata da zero; `.p2align 3` allinea a 8 byte.
- La sezione dati è scrivibile: uno `str` in `values` cambierebbe l'array.

## Le stringhe sono byte

Una stringa C è una sequenza di byte che termina con 0. Contarne la lunghezza è un ciclo di `ldrb` fino al byte zero:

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

È esattamente ciò che fa `strlen` del C.

```quiz id=asm-mem-q1 type=single skill=asm-memory
? `x1` contiene l'indirizzo di un array di `long`. Quale istruzione carica l'elemento 3?
+ `ldr x0, [x1, #24]`
- `ldr x0, [x1, #3]`
- `ldrb x0, [x1, #3]`
- `mov x0, [x1, #24]`
> Ogni `long` è di 8 byte, quindi l'elemento 3 inizia 24 byte dopo la base.
```

```quiz id=asm-mem-q2 type=truefalse skill=asm-memory
? Dopo `ldr x0, [x1], #8`, il registro x1 è aumentato di 8.
= true
> L'indirizzamento post-indice usa x1 come indirizzo, poi aggiunge lo scostamento a x1.
```

```exercise
asm-ex-sum-array
```

> [!SUMMARY]
> - Alla memoria si accede solo con load e store; si calcola nei registri.
> - L'elemento `i` di un array da 8 byte sta a `base + i << 3`.
> - Le stringhe sono sequenze di byte terminate da zero: leggile con `ldrb`.
