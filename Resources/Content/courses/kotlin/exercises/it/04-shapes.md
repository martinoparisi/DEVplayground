---
id: kt-ex-shapes
title: Figure sealed
---
## Description
Definisci un'interface sealed `Shape` con le data class `Circle(radius: Double)`, `Rect(width: Double, height: Double)` e `Square(side: Double)`. Scrivi `fun area(shape: Shape): Double` con un `when` esaustivo (senza `else`), e `fun describe(shape: Shape): String` che restituisca per esempio `Circle area 3.14` (due decimali, usando `"%.2f".format(...)`).

## Objective
Modellare un insieme chiuso di casi con tipi sealed e data class.

## Explanation
Poiché `Shape` è sealed, `when` copre ogni sottotipo senza un `else`, e ogni ramo può leggere le proprietà del sottotipo grazie agli smart cast. `shape::class.simpleName` dà il nome della classe per la descrizione.

## Hints
1. `sealed interface Shape` e `data class Circle(val radius: Double) : Shape`.
2. `when (shape) { is Circle -> ... }` — non serve il ramo else.
3. Formatta con `"%.2f".format(java.util.Locale.US, value)` per avere sempre il punto come separatore decimale.

## Test names
- Aree
