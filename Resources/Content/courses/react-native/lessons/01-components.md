## React, but native

React Native uses React's component model — props, state, hooks — but instead of HTML elements it renders **native views**: a `<View>` becomes a `UIView` on iOS and an `android.view.View` on Android. Your JavaScript describes the UI; the platform draws it with its own widgets.

| React Native | Web equivalent | Purpose |
|--------------|----------------|---------|
| `View` | `div` | container, layout, styling |
| `Text` | `span`/`p` | **all** text must be inside `Text` |
| `Image` | `img` | local or remote images |
| `TextInput` | `input` | text entry |
| `ScrollView` | scrolling `div` | scrollable content |
| `Pressable` | `button` | touch handling |

The preview below runs real React Native components through **React Native for Web** (bundled, offline) — the same library Expo uses to run apps in a browser:

```html
<div id="root" style="height: 100%"></div>
<script src="dplib://react.js"></script>
<script src="dplib://react-native.js"></script>
<script src="dplib://jsx.js"></script>
<script type="text/jsx">
  import { useState } from "react";
  import { AppRegistry, Image, Pressable, StyleSheet, Text, TextInput, View } from "react-native";

  function Profile() {
    const [name, setName] = useState("Ada");
    const [following, setFollowing] = useState(false);
    return (
      <View style={styles.card}>
        <Image source={{ uri: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'><circle cx='32' cy='32' r='32' fill='%230f766e'/></svg>" }} style={styles.avatar} />
        <Text style={styles.name}>{name}</Text>
        <TextInput value={name} onChangeText={setName} style={styles.input} placeholder="Your name" />
        <Pressable onPress={() => setFollowing(f => !f)} style={[styles.button, following && styles.following]}>
          <Text style={styles.buttonText}>{following ? "Following" : "Follow"}</Text>
        </Pressable>
      </View>
    );
  }

  const styles = StyleSheet.create({
    card: { margin: 24, padding: 20, borderRadius: 16, backgroundColor: "white", alignItems: "center", gap: 12 },
    avatar: { width: 64, height: 64 },
    name: { fontSize: 22, fontWeight: "700" },
    input: { borderWidth: 1, borderColor: "#ccc", borderRadius: 8, padding: 8, width: 200 },
    button: { backgroundColor: "#0f766e", paddingVertical: 10, paddingHorizontal: 24, borderRadius: 20 },
    following: { backgroundColor: "#64748b" },
    buttonText: { color: "white", fontWeight: "600" },
  });

  AppRegistry.registerComponent("App", () => Profile);
  AppRegistry.runApplication("App", { rootTag: document.getElementById("root") });
</script>
```

Things that differ from React on the web:

- Event props are different: `onPress` instead of `onClick`, `onChangeText` (gives the string) instead of `onChange`.
- There's no CSS: styles are JavaScript objects with camelCase properties and unitless numbers (density-independent pixels).
- An app registers its root component with `AppRegistry` (Expo does this for you).

```quiz id=rn-comp-q1 type=single skill=rn-components
? Which component must wrap the string "Hello" in React Native?
+ `<Text>`
- `<View>`
- `<span>`
- None, strings can go anywhere
> Raw text outside <Text> throws an error on native platforms.
```

```quiz id=rn-comp-q2 type=single skill=rn-components
? Which prop reacts to a tap on a Pressable?
+ `onPress`
- `onClick`
- `onTap`
- `onTouch`
> React Native uses onPress for touchables.
```

```exercise
rn-ex-profile
```

> [!SUMMARY]
> - React Native renders real native views from React components.
> - Core components: View, Text, Image, TextInput, ScrollView, Pressable.
> - Text lives in `<Text>`; events are `onPress`, `onChangeText`; styles are JS objects.
