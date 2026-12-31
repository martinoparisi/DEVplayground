---
id: react-ex-like-button
title: Pulsante «mi piace» con lo stato
---
## Description
Costruisci un componente `LikeButton`: un `<button>` che mostra `♡ 0`. Cliccarlo alterna tra «mi piace» (`♥ 1`) e «non mi piace» (`♡ 0`), partendo dalla prop `initialLikes` (predefinita 0). Quando è attivo, il pulsante ha la classe `liked`.

Quindi con `initialLikes={41}` il pulsante mostra `♡ 41`, dopo un clic `♥ 42`, dopo un secondo clic di nuovo `♡ 41`.

## Objective
Tenere uno stato con useState e aggiornarlo da un gestore di eventi.

## Explanation
Una variabile semplice viene azzerata a ogni render e cambiarla non provoca un nuovo render. `useState` mantiene il valore tra un render e l'altro e il setter provoca un nuovo render. Il conteggio è **ricavato** da `liked` invece di essere memorizzato a parte.

## Hints
1. `const [liked, setLiked] = useState(false);`
2. Calcola `initialLikes + (liked ? 1 : 0)` durante il render.
3. Alterna con `setLiked(l => !l)` e imposta `className` in modo condizionale.

## Test names
- Stato iniziale
- Il clic alterna
