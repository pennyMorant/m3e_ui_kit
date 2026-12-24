# m3e_ui_kit example

Shows the colour scheme `M3ETheme` builds: the system's dynamic colours on
Android 12+ (read as Jetpack Compose reads them), with a switch to fall back
to the kit's seed colour.

```sh
flutter run
```

The kit's Android plugin tests (`../android/src/test`) run through this app:

```sh
flutter build apk --config-only
cd android && ./gradlew :m3e_ui_kit:testDebugUnitTest
```
