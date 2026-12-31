---
id: php-ex-cart
title: Classe del carrello
---
## Description
Implementa `final class Cart` con:

- `add(string $sku, float $price, int $qty = 1): void` — somma alla quantità se lo SKU è già nel carrello; `$qty < 1` o `$price < 0` lancia `InvalidArgumentException`.
- `remove(string $sku): void` — toglie lo SKU se presente.
- `total(): float` — somma di prezzo × quantità, arrotondata a 2 decimali.
- `count(): int` — numero totale di articoli (somma delle quantità).

## Objective
Tenere lo stato privato e proteggerlo con la validazione.

## Explanation
Tenere `$items` privato significa che chi chiama deve passare da `add`/`remove`, dove sta la validazione. `array_column` estrae le quantità e `array_sum` le somma.

## Hints
1. Memorizza le righe come `$this->items[$sku] = ["price" => ..., "qty" => ...]`.
2. Usa `?? 0` per leggere la quantità esistente.
3. `unset($this->items[$sku])` toglie una riga.

## Test names
- Aggiunta e totale
- Validazione
