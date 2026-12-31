---
id: rn-ex-profile
title: Profile card
kind: write
difficulty: beginner
runtime: web
lesson: rn-components
skills: rn-components
---
## Description
Build the `App` component with React Native components:

- a `<Text testID="name">` showing the name (state, initially `"Grace"`);
- a `<TextInput testID="input">` controlled by that state (`value` + `onChangeText`);
- a `<Pressable testID="follow">` containing a `<Text>` that reads `Follow`, and `Following` after a press (pressing again toggles back).

## Objective
Use Text, TextInput and Pressable with state.

## Starter
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <style>html, body, #root { height: 100%; margin: 0; } #root { display: flex; }</style>
  <script src="dplib://react.js"></script>
  <script src="dplib://react-native.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { AppRegistry, Text, View } from "react-native";

function App() {
  return (
    <View>
      <Text>TODO</Text>
    </View>
  );
}

AppRegistry.registerComponent("App", () => App);
AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
```

## Solution
```html file=index.html
<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <style>html, body, #root { height: 100%; margin: 0; } #root { display: flex; }</style>
  <script src="dplib://react.js"></script>
  <script src="dplib://react-native.js"></script>
  <script src="dplib://jsx.js"></script>
</head>
<body>
  <div id="root"></div>
  <script type="text/jsx" src="App.jsx"></script>
</body>
</html>
```
```jsx file=App.jsx
import { useState } from "react";
import { AppRegistry, Pressable, StyleSheet, Text, TextInput, View } from "react-native";

function App() {
  const [name, setName] = useState("Grace");
  const [following, setFollowing] = useState(false);
  return (
    <View style={styles.card}>
      <Text testID="name" style={styles.name}>{name}</Text>
      <TextInput testID="input" value={name} onChangeText={setName} style={styles.input} />
      <Pressable testID="follow" onPress={() => setFollowing(f => !f)} style={styles.button}>
        <Text style={styles.buttonText}>{following ? "Following" : "Follow"}</Text>
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  card: { padding: 24, gap: 12 },
  name: { fontSize: 22, fontWeight: "700" },
  input: { borderWidth: 1, borderColor: "#ccc", borderRadius: 8, padding: 8 },
  button: { backgroundColor: "#0f766e", padding: 12, borderRadius: 20, alignItems: "center" },
  buttonText: { color: "white" },
});

AppRegistry.registerComponent("App", () => App);
AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
```

## Explanation
Two pieces of state drive the UI: the name (shared by the `Text` and the controlled `TextInput`) and the follow flag toggled by `onPress`. `testID` is how tests (and tools like Detox) find native views.

## Hints
1. `const [name, setName] = useState("Grace")` and `<TextInput value={name} onChangeText={setName} />`.
2. A second state for `following`, toggled in `onPress`.
3. Put the label inside a `<Text>` inside the `Pressable`.

## Tests
```test name="Initial render"
(() => { const byId = id => document.querySelector(`[data-testid="${id}"]`); return byId("name").textContent === "Grace" && byId("input").value === "Grace" && byId("follow").textContent === "Follow"; })()
```
```test name="Typing updates the name"
(async () => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  const input = byId("input");
  Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set.call(input, "Ada");
  input.dispatchEvent(new Event("input", { bubbles: true }));
  await new Promise(r => setTimeout(r, 30));
  return byId("name").textContent === "Ada";
})()
```
```test name="Pressing toggles follow"
(async () => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  byId("follow").click(); await new Promise(r => setTimeout(r, 30));
  const first = byId("follow").textContent;
  byId("follow").click(); await new Promise(r => setTimeout(r, 30));
  return first === "Following" && byId("follow").textContent === "Follow";
})()
```
