---
id: rn-ex-layout
title: Layout di una schermata con flex
---
## Description
Dai stile alla schermata in modo che:

- `screen` riempia il dispositivo (`flex: 1`);
- `header` sia alto **60** punti;
- `content` prenda tutto lo spazio rimanente (`flex: 1`) e disponga i suoi due figli **in riga**;
- dentro `content`, `left` sia largo la metà di `right` (`flex: 1` e `flex: 2`);
- `footer` sia alto **50** punti.

Mantieni i `testID`.

## Objective
Usare flex, flexDirection e dimensioni fisse con StyleSheet.

## Explanation
Altezze fisse per intestazione e piè di pagina più `flex: 1` sul contenuto è il classico layout di una schermata di app. Cambiare `flexDirection` in `row` rende orizzontale l'asse principale, così i valori di flex `1 : 2` dividono la larghezza.

## Hints
1. `screen: { flex: 1 }` e `content: { flex: 1, flexDirection: "row" }`.
2. `header: { height: 60 }`, `footer: { height: 50 }`.
3. `left: { flex: 1 }`, `right: { flex: 2 }`.

## Test names
- Barre fisse e contenuto flessibile
- Riga divisa 1 : 2
