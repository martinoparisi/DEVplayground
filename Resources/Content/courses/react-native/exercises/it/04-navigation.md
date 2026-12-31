---
id: rn-ex-navigation
title: Un piccolo navigatore stack
---
## Description
Implementa un navigatore stack minimo con lo stato: `stack` è un array di `{ name, params }`, che parte da `[{ name: "List" }]`.

- schermata `List`: tre `Pressable` con `testID="open-1"`, `"open-2"`, `"open-3"` che fanno `navigate("Details", { id })`;
- schermata `Details`: `<Text testID="title">Item {id}</Text>` e un `Pressable` `testID="back"` che torna indietro;
- un'intestazione `<Text testID="depth">` mostra la dimensione dello stack.

Viene mostrata solo la schermata **in cima** allo stack.

## Objective
Modellare la navigazione come stato: aggiungere e togliere.

## Explanation
Lo stato della navigazione è solo un array: `navigate` aggiunge, `goBack` toglie (mai sotto la prima schermata), e l'app mostra la voce in cima. React Navigation funziona allo stesso modo, aggiungendo animazioni, gesti e intestazioni.

## Hints
1. `const [stack, setStack] = useState([{ name: "List", params: {} }])`.
2. `navigate` aggiunge con lo spread; `goBack` usa `slice(0, -1)` quando è aperta più di una schermata.
3. Cerca il componente della voce in cima in un oggetto delle schermate e passagli `route` e `navigation`.

## Test names
- Aggiungere e togliere
