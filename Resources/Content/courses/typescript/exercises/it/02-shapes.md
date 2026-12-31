---
id: ts-ex-shapes
title: Area delle figure
---
## Description
Definisci un'**unione discriminata** `Shape` con tre membri:

- `{ kind: "circle"; radius: number }`
- `{ kind: "rect"; width: number; height: number }`
- `{ kind: "triangle"; base: number; height: number }`

e una funzione `area(shape: Shape): number` che gestisca ogni tipo con uno `switch` su `kind`, compreso un controllo di esaustività con `never` nel `default`.

## Objective
Modellare alternative con un'unione discriminata e restringere su di essa.

## Explanation
Ogni membro dell'unione porta un `kind` letterale. Dentro ogni `case`, TypeScript restringe `shape` a quel membro, quindi accedere a `radius` o `base` è sicuro. L'assegnazione a `never` non compila se viene aggiunto un nuovo tipo senza gestirlo.

## Hints
1. Scrivi l'unione con `|` tra tre tipi oggetto, ognuno con il proprio letterale `kind`.
2. `switch (shape.kind)` e restituisci la formula in ogni `case`.
3. Nel `default`, `const unreachable: never = shape; return unreachable;`.

## Test names
- Rettangolo e triangolo
- Cerchio
