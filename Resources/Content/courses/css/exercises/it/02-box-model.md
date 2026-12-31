---
id: css-ex-box-model
title: Esattamente 300 pixel
---
## Description
La `.card` deve essere **larga esattamente 300px sullo schermo** mantenendo il padding di 20px e il bordo di 2px, e deve essere **centrata orizzontalmente** nella pagina. Ora è più larga di 300px e attaccata a sinistra. Correggi `style.css`.

## Objective
Controllare le dimensioni dei box con `box-sizing` e centrare i blocchi con i margini automatici.

## Explanation
Con `content-box`, la larghezza mostrata è 300 + 40 + 4 = 344px. `border-box` fa includere a `width` padding e bordo. `margin: 0 auto` divide in parti uguali lo spazio orizzontale rimanente.

## Hints
1. Misura: quanto fa 300 + padding + bordo con il box sizing predefinito?
2. `box-sizing: border-box` fa includere alla larghezza padding e bordo.
3. Margini automatici uguali a sinistra e a destra centrano un blocco con larghezza fissa.

## Test names
- La larghezza mostrata è 300px
- Padding e bordo mantenuti
- Centrata
