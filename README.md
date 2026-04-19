# react-native-secure-window (bare RN, no Expo)

A `<SecureWindow>` component that hides its children from screenshots and screen recordings.

- **iOS**: renders children inside a `UITextField` with `isSecureTextEntry = YES`. The system blanks out that layer in screenshots / screen recordings while keeping it visible on screen. Only the children are protected; the rest of the UI is captured normally.
- **Android**: toggles `WindowManager.LayoutParams.FLAG_SECURE` on the activity window while at least one `<SecureWindow>` is mounted (refcounted, so multiple instances are safe). `FLAG_SECURE` is window-wide — the *whole screen* is blocked from capture, not just the children. This matches what `expo-screen-capture` does.

Works on bare React Native — no Expo, no Expo Modules.

---

## Compatibility

- **React Native**: targets RN **0.71+** (uses the `com.facebook.react:react-android` Maven coordinate). For RN <0.71, change the dependency line in `android/build.gradle` to `com.facebook.react:react-native`.
- **Architecture**: **Old architecture only.** Uses `requireNativeComponent` and `RCTViewManager`, which are not Fabric-compatible. If the host app has the New Architecture / Fabric enabled, this view won't render — a Fabric codegen spec would need to be added. Most bare RN templates created in 2024+ default to New Architecture **on**, so check the target app's `newArchEnabled` setting first.
- **iOS**: deployment target **12.0+**.
- **Android**: `minSdkVersion` **21+**.

---

## Install

### 1. Add the package

Drop this folder somewhere your app can resolve it. Two common ways:

**Option A — local file dependency:**

```bash
# from your app root
npm install --save file:../path/to/react-native-secure-window
# or yarn add file:../path/to/react-native-secure-window
```

**Option B — publish to a private registry / npm and install normally.**

### 2. iOS

```bash
cd ios && pod install
```

That's it — autolinking picks it up via the `.podspec`.

### 3. Android

A `react-native.config.js` is included so RN autolinking registers the package automatically — no `MainApplication` edits required. After adding the dependency, just rebuild:

```bash
cd android && ./gradlew clean && cd ..
npx react-native run-android
```

**Manual fallback** (only needed if autolinking fails — e.g. very old RN, custom build setup):

Java:
```java
import com.rnsecurewindow.RNSecureWindowPackage;

@Override
protected List<ReactPackage> getPackages() {
  List<ReactPackage> packages = new PackageList(this).getPackages();
  packages.add(new RNSecureWindowPackage());
  return packages;
}
```

Kotlin:
```kotlin
import com.rnsecurewindow.RNSecureWindowPackage

override fun getPackages(): List<ReactPackage> =
  PackageList(this).packages.apply {
    add(RNSecureWindowPackage())
  }
```

---

## Usage

```jsx
import { SecureWindow } from 'react-native-secure-window';

<SecureWindow style={{ flex: 1 }}>
  <Text>This text is hidden in screenshots and screen recordings.</Text>
</SecureWindow>
```

`SecureWindow` accepts all standard `View` props (`style`, `children`, etc.).
