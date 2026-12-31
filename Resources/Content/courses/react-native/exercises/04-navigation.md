---
id: rn-ex-navigation
title: A tiny stack navigator
kind: write
difficulty: intermediate
runtime: web
lesson: rn-apps
skills: rn-apps
---
## Description
Implement a minimal stack navigator with state: `stack` is an array of `{ name, params }`, starting with `[{ name: "List" }]`.

- `List` screen: three `Pressable`s with `testID="open-1"`, `"open-2"`, `"open-3"` that `navigate("Details", { id })`;
- `Details` screen: `<Text testID="title">Item {id}</Text>` and a `Pressable` `testID="back"` that goes back;
- a header `<Text testID="depth">` shows the stack size.

Only the **top** screen of the stack is rendered.

## Objective
Model navigation as state: push and pop.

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
import { useState } from "react";
import { AppRegistry, Pressable, Text, View } from "react-native";

function App() {
  return <Text testID="depth">1</Text>;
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
import { AppRegistry, Pressable, StyleSheet, Text, View } from "react-native";

function ListScreen({ navigation }) {
  return (
    <View style={styles.gap}>
      {[1, 2, 3].map(id => (
        <Pressable key={id} testID={`open-${id}`} onPress={() => navigation.navigate("Details", { id })}>
          <Text>Open item {id}</Text>
        </Pressable>
      ))}
    </View>
  );
}

function DetailsScreen({ route, navigation }) {
  return (
    <View style={styles.gap}>
      <Text testID="title">Item {route.params.id}</Text>
      <Pressable testID="back" onPress={navigation.goBack}><Text>‹ Back</Text></Pressable>
    </View>
  );
}

const screens = { List: ListScreen, Details: DetailsScreen };

function App() {
  const [stack, setStack] = useState([{ name: "List", params: {} }]);
  const navigation = {
    navigate: (name, params = {}) => setStack(s => [...s, { name, params }]),
    goBack: () => setStack(s => (s.length > 1 ? s.slice(0, -1) : s)),
  };
  const top = stack[stack.length - 1];
  const Screen = screens[top.name];
  return (
    <View style={styles.screen}>
      <Text testID="depth">{stack.length}</Text>
      <Screen route={top} navigation={navigation} />
    </View>
  );
}

const styles = StyleSheet.create({ screen: { flex: 1, padding: 16, gap: 16 }, gap: { gap: 12 } });

AppRegistry.registerComponent("App", () => App);
AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
```

## Explanation
Navigation state is just an array: `navigate` pushes, `goBack` pops (never below the first screen), and the app renders the top entry. React Navigation works the same way, adding animations, gestures and headers.

## Hints
1. `const [stack, setStack] = useState([{ name: "List", params: {} }])`.
2. `navigate` appends with spread; `goBack` uses `slice(0, -1)` when more than one screen is open.
3. Look up the top entry's component in an object of screens and pass `route` and `navigation`.

## Tests
```test name="Push and pop"
(async () => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  const tick = () => new Promise(r => setTimeout(r, 30));
  const start = byId("depth").textContent === "1" && byId("title") === null;
  byId("open-2").click(); await tick();
  const pushed = byId("depth").textContent === "2" && byId("title").textContent === "Item 2" && byId("open-1") === null;
  byId("back").click(); await tick();
  return start && pushed && byId("depth").textContent === "1" && byId("open-3") !== null;
})()
```
