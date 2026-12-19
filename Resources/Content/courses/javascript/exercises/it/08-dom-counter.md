---
id: js-ex-dom-counter
title: Contatore di clic
---
## Description
Completa `script.js` in modo che la pagina funzioni così:

- cliccare **+** (`#plus`) aumenta di 1 il numero in `#value`;
- cliccare **Reset** (`#reset`) lo riporta a 0;
- quando il valore è 10 o più, `#value` riceve la classe `high`; sotto 10 non deve averla.

HTML e CSS sono pronti. Usa l'anteprima mentre lavori; **Verifica** clicca i pulsanti al posto tuo.

## Objective
Selezionare elementi, gestire eventi di clic e aggiornare testo e classi.

## Explanation
Tenere il numero in una variabile e ridisegnare con un'unica funzione `render()` evita di rileggere i numeri dalla pagina. `classList.toggle(name, force)` aggiunge la classe quando `force` è vero e la toglie altrimenti.

## Hints
1. Prendi i tre elementi con `document.querySelector("#...")`.
2. Tieni una variabile `count`; in ogni gestore di clic aggiornala e scrivila in `value.textContent`.
3. `value.classList.toggle("high", count >= 10)` imposta o toglie la classe.

## Test names
- + incrementa
- Reset
- Classe high a 10
