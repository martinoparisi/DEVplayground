## PHP in un paragrafo

PHP fa girare una grande parte del web (WordPress, Wikipedia, le app Laravel). Un file PHP inizia con `<?php`; tutto ciò che segue è codice. Le variabili iniziano con `$`, le istruzioni terminano con `;`, ed `echo` scrive l'output. Il PHP moderno (8.x) ha un vero sistema di tipi, un'esecuzione veloce e un'enorme libreria standard.

```php
<?php
$name = "Rasmus";
$year = 1994;
$languages = 3;

echo "Hello, $name!\n";                       // double quotes interpolate variables
echo 'Single quotes are literal: $name\n', "\n";
echo "PHP was born in {$year}, " . (2026 - $year) . " years ago.\n";   // . concatenates
printf("%s knows %d languages (%.1f per decade)\n", $name, $languages, $languages / 3.2);
```

## Tipi e modalità strict

PHP è a tipizzazione dinamica, ma le funzioni possono dichiarare i tipi dei parametri e del ritorno. Con `declare(strict_types=1);` in cima al file, PHP smette di convertire i valori in silenzio (per esempio la stringa `"5"` nell'intero `5`) e lancia invece un `TypeError`.

```php
<?php
declare(strict_types=1);

function vat(float $net, float $rate = 0.22): float {
    return round($net * (1 + $rate), 2);
}

echo vat(100.0), "\n";
echo vat(80, 0.1), "\n";              // int → float is still allowed

var_dump(10 / 4, intdiv(10, 4), 10 % 4, "10" == 10, "10" === 10);
```

- `==` confronta in modo permissivo dopo aver convertito i tipi; `===` confronta anche il tipo. Usa `===`.
- `var_dump` mostra tipi e valori — ottimo per il debug.
- `null`, `bool`, `int`, `float`, `string`, `array` e gli oggetti sono i tipi principali; `?int` significa «int oppure null».

```quiz id=php-basics-q1 type=predict skill=php-basics lang=php
? Che cosa stampa?
~~~
<?php
$a = 7;
$b = "3";
echo $a . $b, " ", $a + $b, " ", var_export("7" === $a, true), "\n";
~~~
= 73 10 false
> `.` concatena le stringhe, `+` converte in numeri, e `===` verifica anche il tipo.
```

```quiz id=php-basics-q2 type=single skill=php-basics
? Con `declare(strict_types=1);`, che cosa succede chiamando `function double(int $x): int` come `double("4")`?
+ Viene lanciato un TypeError
- Restituisce 8
- Restituisce "44"
> La modalità strict disattiva la conversione dei tipi scalari nelle chiamate di funzione.
```

```exercise
php-ex-invoice
```

> [!SUMMARY]
> - `<?php`, `$variabili`, `;` ed `echo` sono le basi; `.` concatena.
> - Dichiara i tipi sulle funzioni e attiva `strict_types` per un codice prevedibile.
> - Usa `===` invece di `==` per evitare conversioni sorprendenti.
