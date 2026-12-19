---
id: astro-ex-island
title: Un'isola a schede
---
## Description
L'HTML della pagina è già generato (come lo produrrebbe Astro): un `<tab-group>` con tre `button[data-tab]` e tre `section[data-panel]`, tutti i pannelli visibili. Scrivi lo script dell'isola che lo migliora:

- definisci il custom element `tab-group`; quando viene collegato mostra solo il primo pannello (`hidden` sugli altri) e marca il primo pulsante con `aria-selected="true"` (gli altri `"false"`);
- cliccare un pulsante mostra il suo pannello e aggiorna `aria-selected`.

Il resto della pagina deve continuare a funzionare senza JavaScript (per questo l'HTML contiene tutti i pannelli).

## Objective
Idratare HTML generato sul server con un piccolo script — un'isola.

## Explanation
L'HTML è completo e leggibile senza JavaScript. Il custom element lo migliora quando viene eseguito lo script — la stessa idea di miglioramento progressivo di un'isola Astro, solo senza framework.

## Hints
1. `customElements.define("tab-group", class extends HTMLElement { connectedCallback() { … } })`.
2. Raccogli pulsanti e pannelli con `querySelectorAll` e scrivi un metodo `select(name)`.
3. In `select`, alterna `panel.hidden` e `aria-selected` per ogni elemento.

## Test names
- Prima scheda selezionata dopo l'idratazione
- Il clic cambia pannello
