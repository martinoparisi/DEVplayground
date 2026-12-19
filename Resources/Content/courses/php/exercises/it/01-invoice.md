---
id: php-ex-invoice
title: Riga di fattura
---
## Description
Scrivi `function invoiceLine(string $item, int $quantity, float $unitPrice, float $vat = 0.22): string` che restituisca una riga come:

```text
3 x Notebook @ 2.50 = 7.50 + VAT 1.65 = 9.15
```

Tutti gli importi hanno due decimali. Non chiudere il tag PHP: i test aggiungono codice dopo la tua funzione.

## Objective
Scrivere una funzione tipizzata con un argomento predefinito e formattare numeri con `sprintf`.

## Explanation
`sprintf` formatta ogni importo con esattamente due decimali. Arrotondare l'imposta prima di sommarla mantiene coerenti tra loro i numeri stampati.

## Hints
1. Calcola `$net = $quantity * $unitPrice` e da lì l'imposta.
2. `sprintf("%.2f", $x)` dà due decimali; `%d` e `%s` per le altre parti.
3. Arrotonda l'imposta con `round($tax, 2)` prima di calcolare il totale.

## Test names
- IVA predefinita
- IVA personalizzata
