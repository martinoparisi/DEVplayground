## FlatList

Trasformare con map un grande array dentro una `ScrollView` mostra tutte le righe insieme — lento ed esoso di memoria su un telefono. `FlatList` **virtualizza**: mostra solo le righe vicine allo schermo e le ricicla mentre scorri.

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

- `data` + `renderItem({ item, index })` + `keyExtractor` sono l'essenziale.
- `ItemSeparatorComponent`, `ListHeaderComponent`, `ListEmptyComponent` decorano la lista.
- `SectionList` fa lo stesso per dati raggruppati con intestazioni.
- `onEndReached` carica altri dati per lo scorrimento infinito; `refreshing`/`onRefresh` aggiungono il pull-to-refresh.

## Riscontro al tocco

`Pressable` ti dà `onPress`, `onLongPress`, `onPressIn`/`onPressOut`, e una funzione `style` che riceve `{ pressed }` così la riga reagisce mentre il dito è appoggiato. Il riscontro conta sugli schermi touch: non c'è uno stato hover che dica agli utenti che cosa si può toccare.

## Input

`TextInput` si controlla come un input web, con `value` e `onChangeText`. Le props specifiche del mobile scelgono la tastiera e il comportamento giusti: `keyboardType="email-address"`, `secureTextEntry`, `autoCapitalize="none"`, `returnKeyType="search"`, `onSubmitEditing`.

```quiz id=rn-lists-q1 type=single skill=rn-lists
? Perché per 5.000 righe si preferisce FlatList a `items.map` dentro una ScrollView?
+ Mostra solo le righe visibili, mantenendo bassi l'uso di memoria e il tempo di render
- ScrollView non può scorrere in verticale
- map non funziona in React Native
> La virtualizzazione è la caratteristica chiave di FlatList.
```

```quiz id=rn-lists-q2 type=multiple skill=rn-lists
? Quali props di TextInput hanno senso per un campo password?
+ `secureTextEntry`
+ `autoCapitalize="none"`
- `keyboardType="numeric"` per ogni password
+ `textContentType="password"`
> Le password vanno nascoste e non devono avere maiuscole automatiche; le tastiere numeriche vanno bene solo per i PIN.
```

```exercise
rn-ex-shopping-list
```

> [!SUMMARY]
> - FlatList (e SectionList) virtualizzano le liste lunghe; fornisci sempre una key.
> - Pressable gestisce i tocchi ed espone `pressed` per il riscontro visivo.
> - TextInput si controlla con `value`/`onChangeText` e le props della tastiera mobile.
