## Screens and navigation

Apps are made of screens. The standard library is **React Navigation**: a *stack* navigator pushes and pops screens (with the native back gesture), *tabs* switch between sections, *drawers* slide in from the side.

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

(Expo Router offers the same with file-based routes, like Next.js.) Under the hood a stack navigator is just state: an array of `{ name, params }` where `navigate` pushes and `goBack` pops — you'll build one in the exercise.

## Platform differences

`Platform.OS` is `"ios"`, `"android"` or `"web"`. Use `Platform.select({ ios: …, android: … })` for small differences, or files named `Button.ios.js` / `Button.android.js` for big ones. Device features — camera, location, notifications, secure storage, haptics — come from libraries (Expo modules) that wrap the native APIs and ask the user for permission.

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

## From code to the store

**Expo** is the recommended way to start: one command creates a project, and the Expo Go app on your phone runs it instantly over the network.

```bash norun
npx create-expo-app@latest my-app
cd my-app
npx expo start              # scan the QR code with Expo Go, or press i / a for simulators
npx expo run:ios            # native build (needs Xcode)
eas build --platform all    # cloud builds for the App Store / Play Store
```

Store releases need signing credentials: an Apple Developer account for iOS and a Play Console account for Android. Over-the-air updates (EAS Update) can ship JavaScript changes without a new store review — but native code changes always need a new build.

```quiz id=rn-apps-q1 type=single skill=rn-apps
? In a stack navigator, what does `navigation.goBack()` do to the navigation state?
+ Removes the top screen, returning to the previous one
- Clears every screen
- Pushes a copy of the current screen
- Switches to the first tab
> A stack is literally a stack: navigate pushes, goBack pops.
```

```quiz id=rn-apps-q2 type=truefalse skill=rn-apps
? An over-the-air update can add a new native camera module to an app already in the store.
= false
> OTA updates replace JavaScript and assets; native code changes require a new build.
```

```exercise
rn-ex-navigation
```

> [!SUMMARY]
> - React Navigation (or Expo Router) organises screens in stacks, tabs and drawers.
> - `Platform.OS` / `Platform.select` handle platform differences; Expo modules expose device APIs.
> - Expo: `create-expo-app`, `expo start`, EAS builds and updates; store releases need signing.
