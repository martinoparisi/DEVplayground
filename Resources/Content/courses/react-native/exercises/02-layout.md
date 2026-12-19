---
id: rn-ex-layout
title: Screen layout with flex
kind: write
difficulty: intermediate
runtime: web
lesson: rn-layout
skills: rn-layout
---
## Description
Style the screen so that:

- `screen` fills the device (`flex: 1`);
- `header` is **60** points tall;
- `content` takes all remaining space (`flex: 1`) and lays out its two children **in a row**;
- inside `content`, `left` is half as wide as `right` (`flex: 1` and `flex: 2`);
- `footer` is **50** points tall.

Keep the `testID`s.

## Objective
Use flex, flexDirection and fixed sizes with StyleSheet.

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
import { AppRegistry, StyleSheet, Text, View } from "react-native";

function App() {
  return (
    <View testID="screen" style={styles.screen}>
      <View testID="header" style={styles.header}><Text>Header</Text></View>
      <View testID="content" style={styles.content}>
        <View testID="left" style={styles.left}><Text>Left</Text></View>
        <View testID="right" style={styles.right}><Text>Right</Text></View>
      </View>
      <View testID="footer" style={styles.footer}><Text>Footer</Text></View>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {},
  header: {},
  content: {},
  left: { backgroundColor: "#99f6e4" },
  right: { backgroundColor: "#5eead4" },
  footer: {},
});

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
import { AppRegistry, StyleSheet, Text, View } from "react-native";

function App() {
  return (
    <View testID="screen" style={styles.screen}>
      <View testID="header" style={styles.header}><Text>Header</Text></View>
      <View testID="content" style={styles.content}>
        <View testID="left" style={styles.left}><Text>Left</Text></View>
        <View testID="right" style={styles.right}><Text>Right</Text></View>
      </View>
      <View testID="footer" style={styles.footer}><Text>Footer</Text></View>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1 },
  header: { height: 60, justifyContent: "center", paddingHorizontal: 16 },
  content: { flex: 1, flexDirection: "row" },
  left: { flex: 1, backgroundColor: "#99f6e4" },
  right: { flex: 2, backgroundColor: "#5eead4" },
  footer: { height: 50, justifyContent: "center", paddingHorizontal: 16 },
});

AppRegistry.registerComponent("App", () => App);
AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
```

## Explanation
Fixed heights for header and footer plus `flex: 1` on the content is the classic app-screen layout. Changing `flexDirection` to `row` makes the main axis horizontal, so the `1 : 2` flex values split the width.

## Hints
1. `screen: { flex: 1 }` and `content: { flex: 1, flexDirection: "row" }`.
2. `header: { height: 60 }`, `footer: { height: 50 }`.
3. `left: { flex: 1 }`, `right: { flex: 2 }`.

## Tests
```test name="Fixed bars and flexible content"
(() => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  const h = id => Math.round(byId(id).getBoundingClientRect().height);
  return h("header") === 60 && h("footer") === 50 && Math.abs(h("content") - (h("screen") - 110)) <= 1 && h("screen") > 300;
})()
```
```test name="Row split 1 : 2"
(() => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  const left = byId("left").getBoundingClientRect(), right = byId("right").getBoundingClientRect();
  return Math.abs(left.top - right.top) < 1 && Math.abs(right.width - 2 * left.width) <= 2;
})()
```
