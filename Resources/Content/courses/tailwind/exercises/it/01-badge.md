---
id: tw-ex-badge
title: Badge di stato
---
## Description
Dai stile ai tre badge `<span>` usando solo classi Tailwind:

- tutti i badge: `rounded-full`, padding orizzontale `px-3`, padding verticale `py-1`, testo piccolo `text-sm`, `font-semibold`;
- `#ok`: sfondo verde `bg-green-100` e testo `text-green-800`;
- `#warn`: `bg-amber-100` e `text-amber-800`;
- `#error`: `bg-red-100` e `text-red-800`.

## Objective
Combinare utilità di spaziatura, tipografia, colore e raggio dei bordi.

## Explanation
Le utilità condivise danno a ogni badge la stessa forma a pillola e lo stesso testo; cambia solo la coppia di colori. I test controllano il CSS effettivamente generato da Tailwind, non solo i nomi delle classi.

## Hints
1. Inizia con `class="rounded-full px-3 py-1 text-sm font-semibold"` su ogni badge.
2. Aggiungi un colore di sfondo e uno del testo per ogni badge.
3. La tonalità 100 per gli sfondi e 800 per il testo mantiene un contrasto sufficiente.

## Test names
- Forma a pillola e padding
- Tre coppie di colori diverse
- Usa la palette richiesta
