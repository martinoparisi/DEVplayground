## FlatList

Mapping a big array inside a `ScrollView` renders every row at once — slow and memory-hungry on a phone. `FlatList` **virtualizes**: it renders only the rows near the screen and recycles them while you scroll.

```html
<div id="root" style="height: 380px; display: flex"></div>
<script src="dplib://react.js"></script>
<script src="dplib://react-native.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useMemo, useState } from "react";
  import { AppRegistry, FlatList, Pressable, StyleSheet, Text, TextInput, View } from "react-native";

  const contacts = Array.from({ length: 200 }, (_, i) => ({ id: String(i + 1), name: `Contact ${i + 1}`, favourite: i % 7 === 0 }));

  function Contacts() {
    const [query, setQuery] = useState("");
    const [selected, setSelected] = useState(null);
    const visible = useMemo(() => contacts.filter(c => c.name.toLowerCase().includes(query.toLowerCase())), [query]);
    return (
      <View style={styles.screen}>
        <TextInput placeholder="Search" value={query} onChangeText={setQuery} style={styles.search} />
        <FlatList
          data={visible}
          keyExtractor={item => item.id}
          renderItem={({ item }) => (
            <Pressable onPress={() => setSelected(item.id)} style={({ pressed }) => [styles.row, pressed && styles.pressed, selected === item.id && styles.selected]}>
              <Text>{item.favourite ? "★ " : ""}{item.name}</Text>
            </Pressable>
          )}
          ItemSeparatorComponent={() => <View style={styles.separator} />}
          ListEmptyComponent={<Text style={styles.empty}>No contacts</Text>}
        />
        <Text style={styles.footer}>{visible.length} contacts · selected {selected ?? "none"}</Text>
      </View>
    );
  }

  const styles = StyleSheet.create({
    screen: { flex: 1, backgroundColor: "white" },
    search: { margin: 12, padding: 10, borderRadius: 10, backgroundColor: "#f1f5f9" },
    row: { paddingVertical: 12, paddingHorizontal: 16 },
    pressed: { backgroundColor: "#e2e8f0" },
    selected: { backgroundColor: "#ccfbf1" },
    separator: { height: 1, backgroundColor: "#e2e8f0", marginLeft: 16 },
    empty: { padding: 24, textAlign: "center", color: "#64748b" },
    footer: { padding: 12, borderTopWidth: 1, borderColor: "#e2e8f0", color: "#334155" },
  });

  AppRegistry.registerComponent("App", () => Contacts);
  AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
</script>
```

- `data` + `renderItem({ item, index })` + `keyExtractor` are the essentials.
- `ItemSeparatorComponent`, `ListHeaderComponent`, `ListEmptyComponent` decorate the list.
- `SectionList` does the same for grouped data with headers.
- `onEndReached` loads more data for infinite scrolling; `refreshing`/`onRefresh` add pull-to-refresh.

## Touch feedback

`Pressable` gives you `onPress`, `onLongPress`, `onPressIn`/`onPressOut`, and a `style` function receiving `{ pressed }` so the row reacts while the finger is down. Feedback matters on touch screens: there is no hover state to tell users what's tappable.

## Inputs

`TextInput` is controlled like a web input, with `value` and `onChangeText`. Mobile-specific props choose the right keyboard and behaviour: `keyboardType="email-address"`, `secureTextEntry`, `autoCapitalize="none"`, `returnKeyType="search"`, `onSubmitEditing`.

```quiz id=rn-lists-q1 type=single skill=rn-lists
? Why is FlatList preferred to `items.map` inside a ScrollView for 5,000 rows?
+ It renders only the visible rows, keeping memory use and render time low
- ScrollView cannot scroll vertically
- map does not work in React Native
> Virtualization is the key feature of FlatList.
```

```quiz id=rn-lists-q2 type=multiple skill=rn-lists
? Which TextInput props make sense for a password field?
+ `secureTextEntry`
+ `autoCapitalize="none"`
- `keyboardType="numeric"` for every password
+ `textContentType="password"`
> Passwords should be hidden and not auto-capitalised; numeric keyboards only fit PINs.
```

```exercise
rn-ex-shopping-list
```

> [!SUMMARY]
> - FlatList (and SectionList) virtualize long lists; always provide a key.
> - Pressable handles taps and exposes `pressed` for visual feedback.
> - TextInput is controlled with `value`/`onChangeText` and mobile keyboard props.
