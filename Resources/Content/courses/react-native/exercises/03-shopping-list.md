---
id: rn-ex-shopping-list
title: Shopping list with FlatList
kind: write
difficulty: intermediate
runtime: web
lesson: rn-lists
skills: rn-lists
---
## Description
Build a shopping list:

- a `TextInput` (`testID="new-item"`) and a `Pressable` (`testID="add"`) that adds the trimmed text as an item (ignore empty text) and clears the input;
- a `FlatList` of items; each row is a `Pressable` with `testID="item-<name>"` that toggles the item as bought; bought rows show `✓ ` before the name;
- a `Text` with `testID="count"` showing `N to buy`;
- when the list is empty, show `<Text testID="empty">Nothing to buy</Text>` via `ListEmptyComponent`.

## Objective
Combine controlled input, FlatList rendering and immutable updates.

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
import { AppRegistry, FlatList, Pressable, Text, TextInput, View } from "react-native";

function App() {
  const [items, setItems] = useState([]);
  return (
    <View>
      <TextInput testID="new-item" />
      <Pressable testID="add"><Text>Add</Text></Pressable>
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
import { AppRegistry, FlatList, Pressable, StyleSheet, Text, TextInput, View } from "react-native";

function App() {
  const [items, setItems] = useState([]);
  const [text, setText] = useState("");

  function add() {
    const name = text.trim();
    if (!name) return;
    setItems(list => [...list, { name, bought: false }]);
    setText("");
  }

  function toggle(name) {
    setItems(list => list.map(i => (i.name === name ? { ...i, bought: !i.bought } : i)));
  }

  return (
    <View style={styles.screen}>
      <View style={styles.row}>
        <TextInput testID="new-item" value={text} onChangeText={setText} style={styles.input} placeholder="Milk" />
        <Pressable testID="add" onPress={add} style={styles.add}><Text style={{ color: "white" }}>Add</Text></Pressable>
      </View>
      <FlatList
        data={items}
        keyExtractor={item => item.name}
        renderItem={({ item }) => (
          <Pressable testID={`item-${item.name}`} onPress={() => toggle(item.name)} style={styles.item}>
            <Text>{item.bought ? "✓ " : ""}{item.name}</Text>
          </Pressable>
        )}
        ListEmptyComponent={<Text testID="empty">Nothing to buy</Text>}
      />
      <Text testID="count">{items.filter(i => !i.bought).length} to buy</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, padding: 16, gap: 12 },
  row: { flexDirection: "row", gap: 8 },
  input: { flex: 1, borderWidth: 1, borderColor: "#ccc", borderRadius: 8, padding: 8 },
  add: { backgroundColor: "#0f766e", paddingHorizontal: 16, justifyContent: "center", borderRadius: 8 },
  item: { paddingVertical: 10 },
});

AppRegistry.registerComponent("App", () => App);
AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
```

## Explanation
The input is controlled; `add` and `toggle` replace the array instead of mutating it. FlatList renders the rows (and the empty component), and the counter is derived from the items.

## Hints
1. Keep `text` in state: `<TextInput value={text} onChangeText={setText} />`.
2. `setItems(list => [...list, { name, bought: false }])` and map to toggle.
3. `ListEmptyComponent` and a derived count.

## Tests
```test name="Empty state"
(() => { const byId = id => document.querySelector(`[data-testid="${id}"]`); return byId("empty") !== null && byId("count").textContent === "0 to buy"; })()
```
```test name="Add and toggle items"
(async () => { const byId = id => document.querySelector(`[data-testid="${id}"]`);
  const tick = () => new Promise(r => setTimeout(r, 30));
  const type = async value => { const input = byId("new-item"); Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set.call(input, value); input.dispatchEvent(new Event("input", { bubbles: true })); await tick(); };
  await type("Milk"); byId("add").click(); await tick();
  await type("   "); byId("add").click(); await tick();
  await type("Eggs"); byId("add").click(); await tick();
  const added = byId("item-Milk") && byId("item-Eggs") && byId("new-item").value === "" && byId("count").textContent === "2 to buy";
  byId("item-Milk").click(); await tick();
  return Boolean(added) && byId("item-Milk").textContent === "✓ Milk" && byId("count").textContent === "1 to buy" && byId("empty") === null;
})()
```
