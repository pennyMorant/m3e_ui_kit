# m3e_ui_kit example

The kit's showcase, screen for screen the KMP kit's sample
(`kmp/sample`): three tabs in the kit's floating nav bar over the spring
tab stack, with the FAB menu.

- **Overview:** the hero card (currency text, scalloped badge, progress),
  two stat bento cards, the capsule bar chart, the ring progress and a
  segmented card list of setting rows, each brought in with a staggered
  entrance.
- **Kit:** the search bar; forms (the step slider card, pills, the loading
  confirm button, the bottom sheet with its text fields, the dialog, the
  floating snack bar), the empty and error states, the skeleton; the
  standard Material 3 Expressive nav bar and the app loading screen.
- **Theme:** light, dark or system; dynamic colour (the system's on
  Android 12+, read as Jetpack Compose reads it) or one of the seed
  colours; haptics; the kit's surface ladder and the scheme's roles.

Every component on screen is the kit's own, as in the KMP sample. Only the
text fields differ in form: Material's `TextField` with the kit's
`M3EInputDecoration`, where the KMP sample has `M3EAmountField` and
`M3EInputField`.

```sh
flutter run
```

The kit's Android plugin tests (`../android/src/test`) run through this app:

```sh
flutter build apk --config-only
cd android && ./gradlew :m3e_ui_kit:testDebugUnitTest
```
