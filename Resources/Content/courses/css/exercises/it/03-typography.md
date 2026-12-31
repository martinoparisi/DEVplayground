---
id: css-ex-typography
title: Un articolo leggibile
---
## Description
Rendi l'articolo comodo da leggere modificando `style.css`:

- paragrafi a `1.125rem` (18px con la dimensione predefinita della radice);
- un'interlinea **senza unità** tra 1.5 e 1.7;
- la larghezza dell'articolo limitata a una lunghezza di riga leggibile (usa `ch`, per esempio `max-width: 65ch`) e centrata;
- l'`h1` a `2rem`.

Usa `rem` (non `px`) per le dimensioni dei font.

## Objective
Applicare una tipografia leggibile con unità relative.

## Explanation
Le dimensioni in `rem` seguono la dimensione del font preferita dall'utente; una `line-height` senza unità scala con ogni elemento; `ch` esprime la lunghezza delle righe in caratteri.

## Hints
1. Seleziona i paragrafi dentro l'articolo: `article p { ... }`.
2. `line-height: 1.6` (senza unità) e `font-size: 1.125rem`.
3. `max-width: 65ch; margin: 0 auto;` sull'articolo.

## Test names
- Paragrafi a 18px
- Interlinea comoda
- Titolo a 32px
- Larghezza limitata e centrata
