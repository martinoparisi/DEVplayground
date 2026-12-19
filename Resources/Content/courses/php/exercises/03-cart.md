---
id: php-ex-cart
title: Shopping cart class
kind: write
difficulty: intermediate
runtime: php
lesson: php-oop
skills: php-oop
---
## Description
Implement `final class Cart` with:

- `add(string $sku, float $price, int $qty = 1): void` — adds to the quantity if the SKU is already in the cart; `$qty < 1` or `$price < 0` throws `InvalidArgumentException`.
- `remove(string $sku): void` — removes the SKU if present.
- `total(): float` — sum of price × quantity, rounded to 2 decimals.
- `count(): int` — total number of items (sum of quantities).

## Objective
Keep state private and protect it with validation.

## Starter
```php
<?php
final class Cart
{
    public array $items = [];

    public function add(string $sku, float $price, int $qty = 1): void
    {
        $this->items[$sku] = $price;
    }
}
```

## Solution
```php
<?php
final class Cart
{
    /** @var array<string, array{price: float, qty: int}> */
    private array $items = [];

    public function add(string $sku, float $price, int $qty = 1): void
    {
        if ($qty < 1 || $price < 0) {
            throw new InvalidArgumentException("Invalid price or quantity");
        }
        $current = $this->items[$sku]["qty"] ?? 0;
        $this->items[$sku] = ["price" => $price, "qty" => $current + $qty];
    }

    public function remove(string $sku): void
    {
        unset($this->items[$sku]);
    }

    public function total(): float
    {
        $sum = 0.0;
        foreach ($this->items as $line) {
            $sum += $line["price"] * $line["qty"];
        }
        return round($sum, 2);
    }

    public function count(): int
    {
        return array_sum(array_column($this->items, "qty"));
    }
}
```

## Explanation
Keeping `$items` private means callers must go through `add`/`remove`, where validation lives. `array_column` extracts the quantities and `array_sum` adds them.

## Hints
1. Store lines as `$this->items[$sku] = ["price" => ..., "qty" => ...]`.
2. Use `?? 0` to read the existing quantity.
3. `unset($this->items[$sku])` removes a line.

## Tests
```test name="Add and total"
@@append
$cart = new Cart();
$cart->add("mug", 8.5, 2);
$cart->add("pen", 1.2);
$cart->add("mug", 8.5);
echo $cart->count(), " ", $cart->total(), "\n";
$cart->remove("pen");
echo $cart->count(), " ", $cart->total(), "\n";
@@expect
4 26.7
3 25.5
```
```test name="Validation" hidden
@@append
$cart = new Cart();
try { $cart->add("x", 1.0, 0); echo "no error\n"; } catch (InvalidArgumentException $e) { echo "rejected\n"; }
echo $cart->count(), "\n";
@@expect
rejected
0
```
