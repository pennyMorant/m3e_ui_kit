# m3e_ui_kit example

The kit's showcase, screen for screen the KMP kit's sample
(`kmp/sample`): three tabs in the kit's floating nav bar over the spring
tab stack, with the FAB menu.

- **Overview:** the hero card (currency text, scalloped badge, progress)
  and a segmented card list.
- **Kit:** forms (pills, the loading confirm button, the sheet, the
  dialog, a snackbar), the empty and error states, the skeleton, and the
  standard Material 3 Expressive nav bar.
- **Theme:** light, dark or system; dynamic colour (the system's on
  Android 12+, read as Jetpack Compose reads it) or one of the seed
  colours; haptics; the kit's surface ladder and the scheme's roles.

The KMP sample's bento cards, bar chart, ring progress, staggered entrance,
search bar, slider card and loading screen have no Flutter counterpart yet,
so they are left out. Where the sample uses a kit component Flutter lacks
(the floating snackbar, the sheet, the setting rows), the example uses
Material's own.

```sh
flutter run
```

The kit's Android plugin tests (`../android/src/test`) run through this app:

```sh
flutter build apk --config-only
cd android && ./gradlew :m3e_ui_kit:testDebugUnitTest
```
