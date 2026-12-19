---
id: cpp-ex-grades
title: Report dei voti
---
## Description
Leggi righe di coppie `nome punteggio` finché l'input non termina. Stampa quanti studenti ci sono, il punteggio medio con un decimale e lo studente migliore:

```text
students 3
average 82.7
best Linus 91
```

Se due studenti hanno lo stesso punteggio migliore, tieni il primo. Se non c'è alcun input, stampa `no students`.

## Objective
Leggere con `std::cin` in un ciclo, tenere totali progressivi e formattare l'output con `std::fixed` e `std::setprecision`.

## Explanation
`std::cin >> name >> score` restituisce lo stream, che si converte in `false` alla fine dell'input, quindi il `while` si ferma da solo. `static_cast<double>` evita la divisione intera, e `std::fixed << std::setprecision(1)` stampa esattamente un decimale.

## Hints
1. Cicla con `while (std::cin >> name >> score)`.
2. Tieni `count`, `total`, `bestName` e `bestScore`; aggiorna il migliore solo quando il punteggio è strettamente maggiore.
3. `#include <iomanip>` e stampa con `std::fixed << std::setprecision(1)`.

## Test names
- Tre studenti
- La parità mantiene il primo
- Nessun input
