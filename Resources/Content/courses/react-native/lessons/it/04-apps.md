## Schermate e navigazione

Le app sono fatte di schermate. La libreria standard è **React Navigation**: un navigatore *stack* aggiunge e toglie schermate (con il gesto nativo per tornare indietro), le *tab* passano da una sezione all'altra, i *drawer* scorrono dal lato.

```jsx norun
import { NavigationContainer } from "@react-navigation/native";
import { createNativeStackNavigator } from "@react-navigation/native-stack";

const Stack = createNativeStackNavigator();

export default function App() {
  return (
    <NavigationContainer>
      <Stack.Navigator>
        <Stack.Screen name="Products" component={ProductList} />
        <Stack.Screen name="Details" component={ProductDetails} options={{ title: "Product" }} />
      </Stack.Navigator>
    </NavigationContainer>
  );
}

function ProductList({ navigation }) {
  return <Button title="Open mug" onPress={() => navigation.navigate("Details", { id: 7 })} />;
}

function ProductDetails({ route }) {
  return <Text>Product {route.params.id}</Text>;
}
```

(Expo Router offre lo stesso con route basate sui file, come Next.js.) Sotto il cofano un navigatore stack è solo stato: un array di `{ name, params }` in cui `navigate` aggiunge e `goBack` toglie — ne costruirai uno nell'esercizio.

## Differenze tra piattaforme

`Platform.OS` vale `"ios"`, `"android"` o `"web"`. Usa `Platform.select({ ios: …, android: … })` per le piccole differenze, oppure file chiamati `Button.ios.js` / `Button.android.js` per quelle grandi. Le funzioni del dispositivo — fotocamera, posizione, notifiche, archiviazione sicura, feedback aptico — arrivano da librerie (i moduli Expo) che avvolgono le API native e chiedono il permesso all'utente.

```js
// Platform.select picks the value for the current platform (here we simulate each one).
function select(os, options) {
  return os in options ? options[os] : options.default;
}

const shadow = os => select(os, {
  ios: { shadowColor: "#000", shadowOpacity: 0.2, shadowRadius: 6 },
  android: { elevation: 4 },
  default: { boxShadow: "0 2px 6px rgba(0,0,0,.2)" },
});

for (const os of ["ios", "android", "web"]) console.log(os, JSON.stringify(shadow(os)));
```

## Dal codice allo store

**Expo** è il modo consigliato per iniziare: un comando crea un progetto, e l'app Expo Go sul tuo telefono lo esegue all'istante tramite la rete.

```bash norun
npx create-expo-app@latest my-app
cd my-app
npx expo start              # scan the QR code with Expo Go, or press i / a for simulators
npx expo run:ios            # native build (needs Xcode)
eas build --platform all    # cloud builds for the App Store / Play Store
```

I rilasci sugli store richiedono credenziali di firma: un account Apple Developer per iOS e un account Play Console per Android. Gli aggiornamenti over-the-air (EAS Update) possono distribuire modifiche JavaScript senza una nuova revisione dello store — ma le modifiche al codice nativo richiedono sempre una nuova build.

```quiz id=rn-apps-q1 type=single skill=rn-apps
? In un navigatore stack, che cosa fa `navigation.goBack()` allo stato della navigazione?
+ Toglie la schermata in cima, tornando a quella precedente
- Cancella tutte le schermate
- Aggiunge una copia della schermata corrente
- Passa alla prima tab
> Uno stack è letteralmente una pila: navigate aggiunge, goBack toglie.
```

```quiz id=rn-apps-q2 type=truefalse skill=rn-apps
? Un aggiornamento over-the-air può aggiungere un nuovo modulo nativo per la fotocamera a un'app già sullo store.
= false
> Gli aggiornamenti OTA sostituiscono JavaScript e risorse; le modifiche al codice nativo richiedono una nuova build.
```

```exercise
rn-ex-navigation
```

> [!SUMMARY]
> - React Navigation (o Expo Router) organizza le schermate in stack, tab e drawer.
> - `Platform.OS` / `Platform.select` gestiscono le differenze tra piattaforme; i moduli Expo espongono le API del dispositivo.
> - Expo: `create-expo-app`, `expo start`, build e aggiornamenti EAS; i rilasci sugli store richiedono la firma.
