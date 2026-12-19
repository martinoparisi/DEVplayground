---
id: el-ex-window-state
title: Ripristinare la posizione della finestra
---
## Description
Le app ricordano dove si trovava la loro finestra. Scrivi `restoreBounds(saved, displays)`:

- `saved` è `{ x, y, width, height }` dell'ultima sessione, oppure `null`;
- `displays` è un elenco di aree di lavoro degli schermi `{ x, y, width, height }` (il primo è quello principale);
- se `saved` è `null`, o il **centro** della finestra salvata non sta dentro nessuno schermo, restituisci una finestra 1000×700 centrata sullo schermo principale (arrotondata per difetto);
- altrimenti restituisci `saved`, ma riduci larghezza/altezza in modo che non superino lo schermo che contiene il centro (mantieni x/y).

## Objective
Scrivere logica del processo main indipendente da Electron e facile da testare.

## Explanation
Controllare il centro della finestra (non il suo angolo) tollera finestre leggermente fuori dallo schermo e intercetta quelle rimaste su un monitor non più collegato. Ripiegare su una finestra predefinita centrata mantiene l'app usabile.

## Hints
1. Calcola il centro: `x + width / 2`, `y + height / 2`.
2. Trova lo schermo che lo contiene con `Array.prototype.find`.
3. Centra la finestra predefinita con `Math.floor((display.width - width) / 2)`.

## Test names
- Ripristinare o ricentrare
