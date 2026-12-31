## Un solo tipo di array per tutto

Un `array` PHP è una mappa ordinata: funziona come lista (chiavi intere) **e** come dizionario (chiavi stringa).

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

## Helper funzionali

`array_map`, `array_filter`, `array_reduce` e le funzioni di ordinamento (`sort`, `usort`, `ksort`, `arsort`…) coprono la maggior parte dell'elaborazione dei dati. Le **arrow function** (`fn($x) => ...`) catturano automaticamente le variabili dell'ambito esterno:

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

> [!MISTAKE] array_filter mantiene le chiavi
> `array_filter` conserva le chiavi originali, quindi il risultato può essere `[0 => ..., 2 => ...]`. Racchiudilo in `array_values(...)` quando ti serve una lista pulita.

```quiz id=php-arrays-q1 type=predict skill=php-arrays lang=php
? Che cosa stampa?
~~~
<?php
$n = [5, 2, 9, 4];
$even = array_filter($n, fn($x) => $x % 2 === 0);
echo implode(",", array_keys($even)), " ", implode(",", array_values($even)), "\n";
~~~
= 1,3 2,4
> Gli elementi tenuti mantengono le loro chiavi originali 1 e 3.
```

```quiz id=php-arrays-q2 type=multiple skill=php-arrays
? Quali espressioni restituiscono "none" quando `$data` non ha la chiave "x"?
+ `$data["x"] ?? "none"`
+ `isset($data["x"]) ? $data["x"] : "none"`
- `$data["x"] ?: "none"` (senza avvisi)
> `?:` legge comunque la chiave mancante (generando un avviso); `??` e `isset` no.
```

```exercise
php-ex-word-stats
```

> [!SUMMARY]
> - Gli array sono mappe ordinate: liste e dizionari in un unico tipo.
> - `foreach ($a as $k => $v)` scorre; `??` fornisce valori predefiniti per le chiavi mancanti.
> - `array_map`/`array_filter`/`array_reduce` + arrow function esprimono le trasformazioni dei dati.
