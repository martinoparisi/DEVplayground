## React, ma nativo

React Native usa il modello a componenti di React — props, stato, hook — ma invece degli elementi HTML mostra **view native**: una `<View>` diventa una `UIView` su iOS e una `android.view.View` su Android. Il tuo JavaScript descrive la UI; la piattaforma la disegna con i propri widget.

| React Native | Equivalente web | Scopo |
|--------------|----------------|---------|
| `View` | `div` | contenitore, layout, stile |
| `Text` | `span`/`p` | **tutto** il testo deve stare dentro `Text` |
| `Image` | `img` | immagini locali o remote |
| `TextInput` | `input` | inserimento di testo |
| `ScrollView` | `div` che scorre | contenuto scorrevole |
| `Pressable` | `button` | gestione del tocco |

L'anteprima qui sotto esegue veri componenti React Native tramite **React Native for Web** (incluso, offline) — la stessa libreria che Expo usa per eseguire le app in un browser:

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

Cose diverse rispetto a React sul web:

- Le props degli eventi sono diverse: `onPress` invece di `onClick`, `onChangeText` (dà la stringa) invece di `onChange`.
- Non c'è CSS: gli stili sono oggetti JavaScript con proprietà in camelCase e numeri senza unità (pixel indipendenti dalla densità).
- Un'app registra il suo componente principale con `AppRegistry` (Expo lo fa per te).

```quiz id=rn-comp-q1 type=single skill=rn-components
? Quale componente deve contenere la stringa "Hello" in React Native?
+ `<Text>`
- `<View>`
- `<span>`
- Nessuno, le stringhe possono stare ovunque
> Il testo grezzo fuori da <Text> lancia un errore sulle piattaforme native.
```

```quiz id=rn-comp-q2 type=single skill=rn-components
? Quale prop reagisce a un tocco su un Pressable?
+ `onPress`
- `onClick`
- `onTap`
- `onTouch`
> React Native usa onPress per gli elementi toccabili.
```

```exercise
rn-ex-profile
```

> [!SUMMARY]
> - React Native mostra vere view native a partire dai componenti React.
> - Componenti principali: View, Text, Image, TextInput, ScrollView, Pressable.
> - Il testo sta in `<Text>`; gli eventi sono `onPress`, `onChangeText`; gli stili sono oggetti JS.
