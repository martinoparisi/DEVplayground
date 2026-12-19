---
id: rn-ex-shopping-list
title: Lista della spesa con FlatList
---
## Description
Costruisci una lista della spesa:

- un `TextInput` (`testID="new-item"`) e un `Pressable` (`testID="add"`) che aggiunge il testo senza spazi iniziali e finali come elemento (ignora il testo vuoto) e svuota l'input;
- una `FlatList` degli elementi; ogni riga è un `Pressable` con `testID="item-<nome>"` che segna l'elemento come comprato o no; le righe comprate mostrano `✓ ` prima del nome;
- un `Text` con `testID="count"` che mostra `N to buy`;
- quando la lista è vuota, mostra `<Text testID="empty">Nothing to buy</Text>` tramite `ListEmptyComponent`.

## Objective
Combinare input controllato, render con FlatList e aggiornamenti immutabili.

## Explanation
L'input è controllato; `add` e `toggle` sostituiscono l'array invece di modificarlo. FlatList mostra le righe (e il componente per la lista vuota), e il contatore viene ricavato dagli elementi.

## Hints
1. Tieni `text` nello stato: `<TextInput value={text} onChangeText={setText} />`.
2. `setItems(list => [...list, { name, bought: false }])` e map per alternare.
3. `ListEmptyComponent` e un conteggio ricavato.

## Test names
- Stato vuoto
- Aggiungere e alternare elementi
