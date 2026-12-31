## Classes with typed properties

PHP 8 classes support typed properties, **constructor property promotion** (declare and assign properties in the constructor signature) and `readonly` properties that can be set only once.

```php
<?php
declare(strict_types=1);

final class Product
{
    public function __construct(
        public readonly string $name,
        private float $price,
        private int $stock = 0,
    ) {
        if ($price < 0) {
            throw new InvalidArgumentException("Price cannot be negative");
        }
    }

    public function price(): float { return $this->price; }

    public function sell(int $quantity): void
    {
        if ($quantity > $this->stock) {
            throw new RuntimeException("Only {$this->stock} {$this->name} left");
        }
        $this->stock -= $quantity;
    }

    public function stock(): int { return $this->stock; }
}

$mug = new Product("mug", 8.5, 3);
$mug->sell(2);
echo "{$mug->name}: {$mug->stock()} left at {$mug->price()}\n";
try {
    $mug->sell(5);
} catch (RuntimeException $e) {
    echo "Error: ", $e->getMessage(), "\n";
}
```

`$this->` accesses the current object; `->` calls methods and reads properties; `new` creates objects.

## Interfaces and enums

An **interface** lists methods a class promises to implement. **Enums** (PHP 8.1) describe a fixed set of values; backed enums map each case to a string or int. `match` is a strict, expression-based `switch`:

```php
<?php
interface Shipping
{
    public function cost(float $weightKg): float;
}

enum Zone: string
{
    case Domestic = "dom";
    case Europe = "eu";
    case World = "world";
}

final class Courier implements Shipping
{
    public function __construct(private Zone $zone) {}

    public function cost(float $weightKg): float
    {
        $base = match ($this->zone) {
            Zone::Domestic => 5.0,
            Zone::Europe => 12.0,
            Zone::World => 25.0,
        };
        return $base + 1.5 * ceil($weightKg);
    }
}

foreach (["dom", "eu", "world"] as $code) {
    $zone = Zone::from($code);
    printf("%-8s %.2f\n", $zone->name, (new Courier($zone))->cost(2.3));
}
```

`match` compares with `===` and throws `UnhandledMatchError` if no arm matches — no silent fall-through.

```quiz id=php-oop-q1 type=predict skill=php-oop lang=php
? What does this print?
~~~
<?php
class Counter {
    private int $count = 0;
    public function increment(): static { $this->count++; return $this; }
    public function value(): int { return $this->count; }
}
$c = new Counter();
echo $c->increment()->increment()->increment()->value(), "\n";
~~~
= 3
> Returning `$this` enables a fluent, chainable interface.
```

```quiz id=php-oop-q2 type=truefalse skill=php-oop
? A `readonly` property can be changed later by a method of the same class.
= false
> Readonly properties can be initialised once (normally in the constructor) and never modified afterwards.
```

```exercise
php-ex-cart
```

> [!SUMMARY]
> - Constructor promotion + typed/readonly properties keep classes short and safe.
> - Interfaces describe capabilities; enums model fixed sets of values.
> - `match` is strict, returns a value and fails loudly on unknown input.
