---
id: swift-ex-shapes
title: Figure orientate ai protocolli
---
## Description
Definisci un protocollo `Shape` con `var area: Double { get }` e `var perimeter: Double { get }`, e due struct che lo adottano: `Rectangle(width:height:)` e `Circle(radius:)`. Poi scrivi `func summary(_ shapes: [any Shape]) -> String` che restituisca l'area totale e il perimetro totale arrotondati a due decimali: `"area 13.14 perimeter 20.28"`.

## Objective
Dichiarare un protocollo, adottarlo nelle struct e lavorare con un array di valori esistenziali.

## Explanation
Le proprietà calcolate soddisfano i requisiti `{ get }` del protocollo. `[any Shape]` contiene valori di tipi concreti diversi, e `reduce` somma una proprietà su tutti.

## Hints
1. Aggiungi i due requisiti `{ get }` al protocollo.
2. Implementali come proprietà calcolate in ogni struct.
3. `shapes.reduce(0) { $0 + $1.area }`, poi formatta con `String(format:)`.

## Test names
- Figure miste
- Vuoto
