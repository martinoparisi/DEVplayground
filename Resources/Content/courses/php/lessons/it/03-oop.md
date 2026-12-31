## Classi con proprietà tipizzate

Le classi di PHP 8 supportano proprietà tipizzate, la **promozione delle proprietà nel costruttore** (dichiarare e assegnare le proprietà nella firma del costruttore) e le proprietà `readonly` che si possono impostare una sola volta.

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

`$this->` accede all'oggetto corrente; `->` chiama i metodi e legge le proprietà; `new` crea gli oggetti.

## Interface ed enum

Un'**interface** elenca i metodi che una classe promette di implementare. Gli **enum** (PHP 8.1) descrivono un insieme fisso di valori; gli enum con valore associano ogni caso a una stringa o a un int. `match` è uno `switch` rigoroso basato sulle espressioni:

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

`match` confronta con `===` e lancia `UnhandledMatchError` se nessun ramo corrisponde — nessun passaggio silenzioso al caso successivo.

```quiz id=php-oop-q1 type=predict skill=php-oop lang=php
? Che cosa stampa?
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
> Restituire `$this` permette un'interfaccia fluente e concatenabile.
```

```quiz id=php-oop-q2 type=truefalse skill=php-oop
? Una proprietà `readonly` può essere cambiata in seguito da un metodo della stessa classe.
= false
> Le proprietà readonly si possono inizializzare una volta (di solito nel costruttore) e mai più modificare.
```

```exercise
php-ex-cart
```

> [!SUMMARY]
> - Promozione nel costruttore + proprietà tipizzate/readonly mantengono le classi brevi e sicure.
> - Le interface descrivono capacità; gli enum modellano insiemi fissi di valori.
> - `match` è rigoroso, restituisce un valore e fallisce in modo evidente sull'input sconosciuto.
