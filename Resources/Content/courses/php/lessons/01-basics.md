## PHP in one paragraph

PHP powers a large share of the web (WordPress, Wikipedia, Laravel apps). A PHP file starts with `<?php`; everything after it is code. Variables start with `$`, statements end with `;`, and `echo` writes output. Modern PHP (8.x) has a real type system, fast execution and a huge standard library.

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

## Types and strict mode

PHP is dynamically typed, but functions can declare parameter and return types. With `declare(strict_types=1);` at the top of the file, PHP stops silently converting values (for example the string `"5"` into the integer `5`) and throws a `TypeError` instead.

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

- `==` compares loosely after converting types; `===` also compares the type. Use `===`.
- `var_dump` shows types and values — great for debugging.
- `null`, `bool`, `int`, `float`, `string`, `array` and objects are the core types; `?int` means "int or null".

```quiz id=php-basics-q1 type=predict skill=php-basics lang=php
? What does this print?
~~~
<?php
$a = 7;
$b = "3";
echo $a . $b, " ", $a + $b, " ", var_export("7" === $a, true), "\n";
~~~
= 73 10 false
> `.` concatenates strings, `+` converts to numbers, and `===` also checks the type.
```

```quiz id=php-basics-q2 type=single skill=php-basics
? With `declare(strict_types=1);`, what happens when calling `function double(int $x): int` as `double("4")`?
+ A TypeError is thrown
- It returns 8
- It returns "44"
> Strict mode disables scalar type coercion for function calls.
```

```exercise
php-ex-invoice
```

> [!SUMMARY]
> - `<?php`, `$variables`, `;` and `echo` are the basics; `.` concatenates.
> - Declare types on functions and enable `strict_types` for predictable code.
> - Use `===` instead of `==` to avoid surprising conversions.
