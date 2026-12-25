# M3E UI Kit

One Material 3 Expressive design system, implemented twice:

| Folder | Stack | Package / module |
|---|---|---|
| [`flutter/`](flutter/) | Flutter 3.50+, `material_ui` | Dart package `m3e_ui_kit` |
| [`kmp/`](kmp/) | Kotlin Multiplatform / Compose Multiplatform (Android 13+, iOS) | Gradle module `:m3e-uikit` |
| [`tokens/`](tokens/) | Shared design tokens (`m3e-tokens.json`) | — |

The reference is native Android: the KMP kit on Android is Jetpack Compose
Material 3 Expressive, and the Flutter kit follows it, colour for colour and
motion for motion. On iOS the KMP kit follows Apple's native style instead,
so only Flutter and KMP Android are kept identical.

Shared design values live in `tokens/m3e-tokens.json`. After changing one, run
`python3 tools/gen_tokens.py`: it writes the constants both kits read
(`M3ETokens` in `flutter/lib/src/theme/m3e_tokens.g.dart` and in
`kmp/.../theme/M3ETokens.kt`) for the brand seed colour, corner radii, motion,
easing and haptics. CI fails if the generated files are out of date. The
`navbar` section is the exception: the two floating bars keep those values in
their own code, so mirror a change there by hand.

## Using the kits

Flutter (path or Git dependency):

```yaml
dependencies:
  material_ui: ^1.14.0
  m3e_ui_kit:
    path: ../m3e_ui_kit/flutter
```

Kotlin Multiplatform: see [`kmp/README.md`](kmp/README.md).

## Verifying

```bash
# Flutter
cd flutter && flutter analyze && flutter test

# Kotlin Multiplatform
cd kmp && ./gradlew :m3e-uikit:allTests :androidApp:assembleDebug :m3e-uikit:compileKotlinIosSimulatorArm64
```

## License

Copyright 2026 pennyMorant.

Licensed under the [Apache License, Version 2.0](LICENSE). The license covers everything in this repository: `flutter/`, `kmp/` and `tokens/`.

Some files are copies or ports of Apache-2.0 code from Google and The Android
Open Source Project, and keep their original copyright headers: the Material
Color Utilities (`color/mcu/` in both kits), the Flutter plugin's dynamic-colour
code (from Compose material3), and the Flutter ports of Compose's
`ShortNavigationBar` and FAB menu (`flutter/lib/src/navigation/`).
