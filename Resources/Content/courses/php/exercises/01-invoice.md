---
id: php-ex-invoice
title: Invoice line
kind: write
difficulty: beginner
runtime: php
lesson: php-basics
skills: php-basics
---
## Description
Write `function invoiceLine(string $item, int $quantity, float $unitPrice, float $vat = 0.22): string` returning a line like:

```text
3 x Notebook @ 2.50 = 7.50 + VAT 1.65 = 9.15
```

All money values have two decimals. Do not close the PHP tag: the tests add code after your function.

## Objective
Write a typed function with a default argument and format numbers with `sprintf`.

## Starter
```php
<?php
declare(strict_types=1);

function invoiceLine(string $item, int $quantity, float $unitPrice, float $vat = 0.22): string
{
    return "$quantity x $item";
}
```

## Solution
```php
<?php
declare(strict_types=1);

function invoiceLine(string $item, int $quantity, float $unitPrice, float $vat = 0.22): string
{
    $net = $quantity * $unitPrice;
    $tax = round($net * $vat, 2);
    return sprintf("%d x %s @ %.2f = %.2f + VAT %.2f = %.2f", $quantity, $item, $unitPrice, $net, $tax, $net + $tax);
}
```

## Explanation
`sprintf` formats every amount with exactly two decimals. Rounding the tax before adding it keeps the printed numbers consistent with each other.

## Hints
1. Compute `$net = $quantity * $unitPrice` and the tax from it.
2. `sprintf("%.2f", $x)` gives two decimals; `%d` and `%s` for the other parts.
3. Round the tax with `round($tax, 2)` before computing the total.

## Tests
```test name="Default VAT"
@@append
echo invoiceLine("Notebook", 3, 2.5), "\n";
@@expect
3 x Notebook @ 2.50 = 7.50 + VAT 1.65 = 9.15
```
```test name="Custom VAT" hidden
@@append
echo invoiceLine("Book", 1, 20.0, 0.04), "\n";
@@expect
1 x Book @ 20.00 = 20.00 + VAT 0.80 = 20.80
```
