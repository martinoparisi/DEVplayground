---
id: rn-ex-profile
title: Scheda profilo
---
## Description
Costruisci il componente `App` con i componenti di React Native:

- un `<Text testID="name">` che mostra il nome (stato, inizialmente `"Grace"`);
- un `<TextInput testID="input">` controllato da quello stato (`value` + `onChangeText`);
- un `<Pressable testID="follow">` che contiene un `<Text>` con scritto `Follow`, e `Following` dopo una pressione (premendo di nuovo torna indietro).

## Objective
Usare Text, TextInput e Pressable con lo stato.

## Explanation
Due pezzi di stato guidano la UI: il nome (condiviso dal `Text` e dal `TextInput` controllato) e il flag «segui» alternato da `onPress`. `testID` è il modo in cui i test (e strumenti come Detox) trovano le view native.

## Hints
1. `const [name, setName] = useState("Grace")` e `<TextInput value={name} onChangeText={setName} />`.
2. Un secondo stato per `following`, alternato in `onPress`.
3. Metti l'etichetta dentro un `<Text>` dentro il `Pressable`.

## Test names
- Render iniziale
- Scrivere aggiorna il nome
- Premere alterna «segui»
