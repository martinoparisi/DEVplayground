---
id: web-proj-portfolio-3
title: "Portfolio 3/3: filtri e modalità scura"
---
## Description
Ora l'HTML ha un pulsante `#theme`, i pulsanti di filtro `.filters button[data-filter]` (`all`, `math`, `music`) e carica `script.js`. Implementa:

1. **Filtri**: cliccare un filtro mostra solo le schede i cui `data-tags` includono quel tag (`all` mostra tutto) impostando `hidden` sulle altre; il pulsante cliccato riceve `aria-pressed="true"`, gli altri `"false"`.
2. **Modalità scura**: il pulsante `#theme` alterna `data-theme="dark"`/`"light"` su `<html>`, salva la scelta in `localStorage` (chiave `theme`) e la ripristina al caricamento. Il suo testo è `Dark mode` con il tema chiaro e `Light mode` con quello scuro.
3. In `style.css`, `:root[data-theme="dark"]` ridefinisce le quattro variabili di colore.

## Objective
Migliorare una pagina funzionante con JavaScript, stato nel DOM e persistenza.

## Explanation
Poiché i colori erano variabili, la modalità scura è solo un secondo insieme di valori scelto da un attributo su `<html>`. Il filtro alterna l'attributo standard `hidden`, e `aria-pressed` dice alle tecnologie assistive quale filtro è attivo. Senza JavaScript la pagina mostra comunque tutti i progetti.

## Hints
1. Alterna `document.documentElement.dataset.theme` e salvalo con `localStorage.setItem("theme", …)`.
2. Al caricamento, leggi `localStorage.getItem("theme")` e applicalo.
3. Per i filtri: `card.hidden = tag !== "all" && !card.dataset.tags.split(" ").includes(tag)`.

## Test names
- Filtri
- La modalità scura si alterna e resta salvata
