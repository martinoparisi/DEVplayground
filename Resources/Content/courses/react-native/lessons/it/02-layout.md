## StyleSheet

Gli stili sono oggetti creati con `StyleSheet.create`, che convalida i nomi delle proprietà e permette alla piattaforma di ottimizzarli. Combina gli stili con gli array — le voci successive vincono, e le voci `false`/`null` vengono ignorate, il che rende facili gli stili condizionali: `style={[styles.row, isActive && styles.active]}`.

I numeri non hanno unità: `padding: 16` significa 16 punti indipendenti dalla densità, la stessa dimensione fisica su ogni schermo.

## Flexbox, con i valori predefiniti del mobile

Ogni `View` è un contenitore flex. Due valori predefiniti sono diversi rispetto al web:

| Proprietà | Predefinito in React Native | Predefinito sul web |
|----------|---------------------|-------------|
| `flexDirection` | `column` | `row` |
| `alignContent` / `flexShrink` | `flex-start` / `0` | `stretch` / `1` |

`flex: 1` significa «prendi tutto lo spazio rimanente lungo l'asse principale» — il modo abituale di far riempire il dispositivo a una schermata.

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

L'intestazione e la barra delle schede hanno altezze fisse; `body` prende il resto (`flex: 1`), e al suo interno i due riquadri si dividono la larghezza 1 : 2.

## Schermi diversi

Usa `useWindowDimensions()` per adattare i layout (`width > 600` → layout per tablet), le percentuali per le dimensioni relative, e `SafeAreaView`/i margini dell'area sicura perché il contenuto eviti il notch e l'indicatore della home.

```quiz id=rn-layout-q1 type=single skill=rn-layout
? Tre figli dentro una `<View>` semplice senza stili vengono disposti…
+ in verticale, uno sotto l'altro
- in orizzontale, uno accanto all'altro
- uno sopra l'altro
> In React Native flexDirection vale column per default.
```

```quiz id=rn-layout-q2 type=predict skill=rn-layout lang=javascript
? Due fratelli hanno `flex: 1` e `flex: 3` in una colonna alta 400 punti senza altri contenuti. Quanto è alto il secondo? (Rispondi con il numero di punti.)
~~~
const total = 400, a = 1, b = 3;
console.log(total * b / (a + b));
~~~
= 300
> Lo spazio rimanente viene diviso in proporzione ai valori di flex: 3/4 di 400.
```

```exercise
rn-ex-layout
```

> [!SUMMARY]
> - `StyleSheet.create` + array di stili per gli stili condizionali; i numeri sono punti indipendenti dalla densità.
> - Flexbox con `column` come direzione predefinita; `flex: 1` riempie lo spazio rimanente.
> - Adattati agli schermi con `useWindowDimensions` e le aree sicure.
