---
id: php-ex-word-stats
title: Word statistics
kind: write
difficulty: intermediate
runtime: php
lesson: php-arrays
skills: php-arrays
---
## Description
Write `function topWords(string $text, int $n): array` returning an associative array `word => count` with the `$n` most frequent words (lower-case, letters only — split on anything that isn't a letter), most frequent first and alphabetical for ties.

## Objective
Use `preg_split`, counting with arrays, and `uksort`/`uasort`.

## Starter
```php
<?php
function topWords(string $text, int $n): array
{
    return array_count_values(explode(" ", $text));
}
```

## Solution
```php
<?php
function topWords(string $text, int $n): array
{
    $words = preg_split('/[^a-z]+/', strtolower($text), -1, PREG_SPLIT_NO_EMPTY);
    $counts = array_count_values($words);
    uksort($counts, fn($a, $b) => [$counts[$b], $a] <=> [$counts[$a], $b]);
    return array_slice($counts, 0, $n, true);
}
```

## Explanation
`preg_split` with `PREG_SPLIT_NO_EMPTY` extracts words. Comparing arrays with the spaceship operator `<=>` compares element by element: count descending (note `$b` first), then word ascending. `array_slice(..., true)` keeps the string keys.

## Hints
1. `preg_split('/[^a-z]+/', strtolower($text), -1, PREG_SPLIT_NO_EMPTY)`.
2. `array_count_values` counts for you.
3. Sort keys with `uksort` using `[$counts[$b], $a] <=> [$counts[$a], $b]`.

## Tests
```test name="Top words"
@@append
print_r(topWords("The cat, the hat... and THE bat & a cat!", 3));
@@expect
Array
(
    [the] => 3
    [cat] => 2
    [a] => 1
)
```
```test name="Small text" hidden
@@append
echo json_encode(topWords("b a", 5)), "\n";
@@expect
{"a":1,"b":1}
```
