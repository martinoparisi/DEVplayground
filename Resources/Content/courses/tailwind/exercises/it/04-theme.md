---
id: tw-ex-theme
title: Un tema per il brand
---
## Description
Aggiungi un blocco `<style type="text/tailwindcss">` con un `@theme` che definisca `--color-brand: #7c3aed;`. Poi:

- dai all'`h1` la classe `text-brand`;
- crea una classe componente `.btn-brand` con `@apply` (dentro `@layer components`) che usi `bg-brand`, `text-white`, `rounded-lg`, `px-4` e `py-2`, e usala sul pulsante.

## Objective
Definire un token del tema ed estrarre una classe componente riutilizzabile.

## Explanation
`--color-brand` in `@theme` fa generare a Tailwind `text-brand` e `bg-brand`. La classe `.btn-brand` raggruppa le utilità del pulsante così lo stesso aspetto si può riusare con una sola classe.

## Hints
1. Metti `@theme { --color-brand: #7c3aed; }` in un blocco `<style type="text/tailwindcss">`.
2. `@layer components { .btn-brand { @apply ...; } }`.
3. Usa `text-brand` sul titolo e `btn-brand` sul pulsante.

## Test names
- Il titolo usa il colore del brand
- Componente pulsante
