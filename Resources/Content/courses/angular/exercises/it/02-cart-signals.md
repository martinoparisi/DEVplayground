---
id: ng-ex-cart-signals
title: Uno store del carrello con i signal
---
## Description
Completa `CartStore` in `main.ts` usando l'API dei signal di `signals.ts` (identica a quella di Angular):

- `items`: un signal che contiene `CartItem[]`;
- `count`: la quantità totale calcolata; `total`: la somma calcolata di `price * quantity` arrotondata a 2 decimali;
- `add(item)`: aggiunge l'articolo, o ne aumenta la quantità se lo stesso `sku` è già presente;
- `remove(sku)`: toglie la riga.

Non modificare mai l'array dentro il signal — imposta sempre un array nuovo.

## Objective
Modellare lo stato con i signal e i valori derivati con computed.

## Explanation
`update` riceve l'array attuale e ne restituisce uno nuovo, così il signal si accorge della modifica (un array modificato con push sarebbe lo stesso oggetto e non si aggiornerebbe nulla). I valori computed si ricalcolano solo quando cambia `items`.

## Hints
1. `count = computed(() => this.items().reduce(...))`.
2. In `add`, usa `this.items.update(list => ...)` con `map` per gli SKU esistenti e lo spread per quelli nuovi.
3. Anche `remove` filtra via lo SKU con `update`.

## Test names
- Aggiungere, unire e rimuovere
- Lo stato viene sostituito, non modificato
