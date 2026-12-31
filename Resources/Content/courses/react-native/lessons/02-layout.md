## StyleSheet

Styles are objects created with `StyleSheet.create`, which validates property names and lets the platform optimise them. Combine styles with arrays — later entries win, and `false`/`null` entries are ignored, which makes conditional styles easy: `style={[styles.row, isActive && styles.active]}`.

Numbers have no units: `padding: 16` means 16 density-independent points, the same physical size on every screen.

## Flexbox, with mobile defaults

Every `View` is a flex container. Two defaults differ from the web:

| Property | React Native default | Web default |
|----------|---------------------|-------------|
| `flexDirection` | `column` | `row` |
| `alignContent` / `flexShrink` | `flex-start` / `0` | `stretch` / `1` |

`flex: 1` means "take all remaining space along the main axis" — the usual way to make a screen fill the device.

```html
<div id="root" style="height: 360px; display: flex"></div>
<script src="dplib://react.js"></script>
<script src="dplib://react-native.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { AppRegistry, StyleSheet, Text, View } from "react-native";

  function Screen() {
    return (
      <View style={styles.screen}>
        <View style={styles.header}><Text style={styles.headerText}>Inbox</Text></View>
        <View style={styles.body}>
          <View style={[styles.box, { backgroundColor: "#99f6e4" }]}><Text>flex: 1</Text></View>
          <View style={[styles.box, { flex: 2, backgroundColor: "#5eead4" }]}><Text>flex: 2</Text></View>
        </View>
        <View style={styles.tabBar}>
          {["Home", "Search", "Profile"].map(t => <Text key={t} style={styles.tab}>{t}</Text>)}
        </View>
      </View>
    );
  }

  const styles = StyleSheet.create({
    screen: { flex: 1, backgroundColor: "#f8fafc" },
    header: { height: 56, justifyContent: "center", paddingHorizontal: 16, backgroundColor: "#0f766e" },
    headerText: { color: "white", fontSize: 18, fontWeight: "600" },
    body: { flex: 1, flexDirection: "row", padding: 12, gap: 12 },
    box: { flex: 1, borderRadius: 12, alignItems: "center", justifyContent: "center" },
    tabBar: { flexDirection: "row", justifyContent: "space-around", paddingVertical: 12, borderTopWidth: 1, borderColor: "#e2e8f0" },
    tab: { color: "#334155" },
  });

  AppRegistry.registerComponent("App", () => Screen);
  AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
</script>
```

The header and tab bar have fixed heights; `body` takes the rest (`flex: 1`), and inside it the two boxes share the width 1 : 2.

## Different screens

Use `useWindowDimensions()` to adapt layouts (`width > 600` → tablet layout), percentages for relative sizes, and `SafeAreaView`/safe-area insets so content avoids the notch and home indicator.

```quiz id=rn-layout-q1 type=single skill=rn-layout
? Three children inside a plain `<View>` without styles are arranged…
+ vertically, one below the other
- horizontally, side by side
- on top of each other
> flexDirection defaults to column in React Native.
```

```quiz id=rn-layout-q2 type=predict skill=rn-layout lang=javascript
? Two siblings have `flex: 1` and `flex: 3` in a 400-point tall column with no other content. How tall is the second one? (Answer with the number of points.)
~~~
const total = 400, a = 1, b = 3;
console.log(total * b / (a + b));
~~~
= 300
> Remaining space is split in proportion to the flex values: 3/4 of 400.
```

```exercise
rn-ex-layout
```

> [!SUMMARY]
> - `StyleSheet.create` + style arrays for conditional styles; numbers are density-independent points.
> - Flexbox with `column` as default direction; `flex: 1` fills remaining space.
> - Adapt to screens with `useWindowDimensions` and safe areas.
