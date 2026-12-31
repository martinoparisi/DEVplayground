## One array type for everything

A PHP `array` is an ordered map: it works as a list (integer keys) **and** as a dictionary (string keys).

```php
<?php
$fruits = ["apple", "pear"];
$fruits[] = "fig";                        // append
$prices = ["apple" => 1.2, "pear" => 0.9, "fig" => 2.5];

echo count($fruits), " fruits, first: {$fruits[0]}\n";
foreach ($prices as $name => $price) {
    printf("%-5s %.2f\n", $name, $price);
}
echo isset($prices["kiwi"]) ? "kiwi known\n" : "no kiwi\n";
echo $prices["kiwi"] ?? "default", "\n";   // null coalescing
```

## Functional helpers

`array_map`, `array_filter`, `array_reduce` and the sorting functions (`sort`, `usort`, `ksort`, `arsort`…) cover most data processing. **Arrow functions** (`fn($x) => ...`) automatically capture variables from the outer scope:

```php
<?php
$orders = [
    ["id" => 1, "customer" => "Ada", "total" => 42.0],
    ["id" => 2, "customer" => "Linus", "total" => 15.5],
    ["id" => 3, "customer" => "Ada", "total" => 8.0],
];
$minimum = 10;

$big = array_filter($orders, fn($o) => $o["total"] >= $minimum);
$ids = array_map(fn($o) => $o["id"], $big);
echo implode(", ", $ids), "\n";

$perCustomer = [];
foreach ($orders as $o) {
    $perCustomer[$o["customer"]] = ($perCustomer[$o["customer"]] ?? 0) + $o["total"];
}
arsort($perCustomer);                     // sort by value, descending, keep keys
print_r($perCustomer);

$sum = array_reduce($orders, fn($carry, $o) => $carry + $o["total"], 0.0);
echo "total $sum\n";
```

> [!MISTAKE] array_filter keeps keys
> `array_filter` preserves the original keys, so the result may be `[0 => ..., 2 => ...]`. Wrap it in `array_values(...)` when you need a clean list.

```quiz id=php-arrays-q1 type=predict skill=php-arrays lang=php
? What does this print?
~~~
<?php
$n = [5, 2, 9, 4];
$even = array_filter($n, fn($x) => $x % 2 === 0);
echo implode(",", array_keys($even)), " ", implode(",", array_values($even)), "\n";
~~~
= 1,3 2,4
> The kept elements retain their original keys 1 and 3.
```

```quiz id=php-arrays-q2 type=multiple skill=php-arrays
? Which expressions return "none" when `$data` has no "x" key?
+ `$data["x"] ?? "none"`
+ `isset($data["x"]) ? $data["x"] : "none"`
- `$data["x"] ?: "none"` (with no warnings)
> `?:` still reads the missing key (raising a warning); `??` and `isset` don't.
```

```exercise
php-ex-word-stats
```

> [!SUMMARY]
> - Arrays are ordered maps: lists and dictionaries in one type.
> - `foreach ($a as $k => $v)` iterates; `??` provides defaults for missing keys.
> - `array_map`/`array_filter`/`array_reduce` + arrow functions express data transformations.
