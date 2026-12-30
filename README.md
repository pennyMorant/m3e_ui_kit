# M3E UI Kit

One Material 3 Expressive design system, in four kits:

| Folder | Stack | Package / module |
|---|---|---|
| [`flutter/`](flutter/) | Flutter 3.50+, `material_ui` | Dart package `m3e_ui_kit` |
| [`kmp/`](kmp/) | Kotlin Multiplatform / Compose Multiplatform (Android 13+, iOS 18+) | Gradle module `:m3e-uikit` |
| [`swift/`](swift/) | SwiftUI (iOS 26+), in iOS's own style | Swift package `M3EUIKit` (manifest at the root) |
| [`nsh/`](nsh/) | [Native Shell](https://nsh.dev) 0.11, TSX: iOS and Android | nshm `m3e-ui-kit` (manifest at the root) |
| [`tokens/`](tokens/) | Shared design tokens (`m3e-tokens.json`) | — |

Flutter and Compose, in Material 3 Expressive:

<table>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/stat_bento-material-dark.webp"><img src="docs/images/stat_bento-material-light.webp" width="260" alt="Stat cards, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/capsule_bar_chart-material-dark.webp"><img src="docs/images/capsule_bar_chart-material-light.webp" width="260" alt="Bar chart, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/form-material-dark.webp"><img src="docs/images/form-material-light.webp" width="260" alt="Form, Material"></picture></td></tr>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/option_sheet-material-dark.webp"><img src="docs/images/option_sheet-material-light.webp" width="260" alt="Option sheet, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/nav_bar-material-dark.webp"><img src="docs/images/nav_bar-material-light.webp" width="260" alt="Bottom navigation, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/confirm_dialog-material-dark.webp"><img src="docs/images/confirm_dialog-material-light.webp" width="260" alt="Confirm dialog, Material"></picture></td></tr>
</table>

SwiftUI, the same components in iOS's style:

<table>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/stat_bento-ios-dark.webp"><img src="docs/images/stat_bento-ios-light.webp" width="260" alt="Stat cards, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/capsule_bar_chart-ios-dark.webp"><img src="docs/images/capsule_bar_chart-ios-light.webp" width="260" alt="Bar chart, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/form-ios-dark.webp"><img src="docs/images/form-ios-light.webp" width="260" alt="Form, SwiftUI"></picture></td></tr>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/option_sheet-ios-dark.webp"><img src="docs/images/option_sheet-ios-light.webp" width="260" alt="Option sheet, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/nav_bar-ios-dark.webp"><img src="docs/images/nav_bar-ios-light.webp" width="260" alt="Bottom navigation, SwiftUI"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/images/confirm_dialog-ios-dark.webp"><img src="docs/images/confirm_dialog-ios-light.webp" width="260" alt="Confirm dialog, SwiftUI"></picture></td></tr>
</table>

Every component is in [the guide](docs/components.md), with a picture and an
example in each kit.

The reference is native Android: the KMP kit on Android is Jetpack Compose
Material 3 Expressive, and the Flutter kit follows it, colour for colour and
motion for motion. Only Flutter and KMP Android are kept identical. The
SwiftUI kit keeps their structure — the same components, parts, states,
spacing and haptic moments — in Apple's native style: Dynamic Type, iOS's
semantic colours with the brand colour as the tint, SF Symbols, the system
tab bar and Liquid Glass ([`swift/README.md`](swift/README.md)). The KMP
kit still draws its Compose UI on iOS too, for apps that share their UI.

Shared design values live in `tokens/m3e-tokens.json`. After changing one, run
`python3 tools/gen_tokens.py`: it writes the constants the kits read
(`M3ETokens` in `flutter/lib/src/theme/m3e_tokens.g.dart`, in
`kmp/.../theme/M3ETokens.kt`, in `swift/.../Theme/M3ETokens.g.swift` and in
`nsh/src/theme/tokens.g.ts`) for the brand seed colour, corner radii, motion,
easing and haptics. CI fails if the generated files are out of date.
The rest is not generated, so a change there must be mirrored by hand:
- `navbar`: the two floating bars keep those values in their own code.
- `brand.schemeVariant` and `brand.dynamicColorDefault`: each kit's
  `M3ETheme` defaults (Expressive, dynamic colour on).

## Using the kits

Flutter, from GitHub:

```yaml
dependencies:
  material_ui: ^1.14.0
  m3e_ui_kit:
    git:
      url: https://github.com/pennyMorant/m3e_ui_kit.git
      path: flutter   # the package sits in the repository's flutter/ folder
      ref: main       # or a tag or commit, to pin a version
```

`pubspec.lock` records the exact commit; `flutter pub upgrade m3e_ui_kit`
moves it to the newest one on `ref`. The kit needs Dart 3.14 and Flutter
3.50 or later; its Android plugin registers itself, as any plugin's does.
For a local checkout, use `path: ../m3e_ui_kit/flutter` instead of `git:`.

Kotlin Multiplatform: see [`kmp/README.md`](kmp/README.md). SwiftUI: see
[`swift/README.md`](swift/README.md). NSH: `nsh add github:pennyMorant/m3e_ui_kit`,
see [`nsh/README.md`](nsh/README.md).

Then see [the guide](docs/README.md): [theming](docs/theming.md) and
[every component](docs/components.md), with an example in each kit. What comes next is in the
[roadmap](ROADMAP.md).

## Verifying

```bash
# Shared values, cross-kit checks, the KMP kit's API docs and the guide
python3 tools/gen_tokens.py --check && python3 tools/check_kits.py && python3 tools/check_examples.py && python3 tools/check_docs.py

# Flutter
cd flutter && flutter analyze && flutter test

# Kotlin Multiplatform
cd kmp && ./gradlew :m3e-uikit:allTests :androidApp:assembleDebug :m3e-uikit:compileKotlinIosSimulatorArm64

# SwiftUI (from the root, where Package.swift is)
swift build && swift test
xcodebuild -scheme M3EUIKit -destination 'generic/platform=iOS Simulator' build
tools/swift_gallery.sh build

# NSH
(cd flutter && dart run tool/nsh_scheme.dart --check)
cd nsh/example && nsh check && nsh build && nsh test
```

## License

Copyright 2026 pennyMorant.

Licensed under the [Apache License, Version 2.0](LICENSE). The license covers everything in this repository: `flutter/`, `kmp/` and `tokens/`.

Some files are copies or ports of others' code, and keep their original
copyright headers:
- Apache-2.0, from Google and The Android Open Source Project: the Material
  Color Utilities (`color/mcu/` in both kits); the Flutter plugin's
  dynamic-colour code (from Compose material3, and `CoreColorUtils.kt` from
  androidx.core); and the Flutter ports of Compose's components: the short
  navigation bar, FAB menu, wide navigation rail, navigation suite
  scaffold, floating toolbar and flexible app bars
  (`flutter/lib/src/navigation/`), the toggle buttons, button groups and
  split button (`flutter/lib/src/controls/`), and the drag handle and wavy
  progress indicators (`flutter/lib/src/primitives/`), with Compose's
  translations of their labels (`flutter/lib/src/platform/`). Two short
  extracts are ported
  inline, each marked where it is: Compose's spring duration estimate
  (`flutter/lib/src/primitives/m3e_badge_pop.dart`) and its linear progress
  drawing (`flutter/lib/src/primitives/m3e_primitives.dart`).
- `flutter/lib/src/color/mcu/utils/kotlin_math.dart` ports fdlibm's cbrt and
  hypot, under Sun Microsystems' permissive notice, which it keeps.
