# Contributing

Thanks for helping. This repository holds four kits that are meant to stay
in step: the Flutter kit (`flutter/`), the Kotlin Multiplatform kit
(`kmp/`), the SwiftUI kit (`swift/`) and the NSH kit (`nsh/`). The design
values they share live in `tokens/m3e-tokens.json`. Everyone here keeps to
the [code of conduct](CODE_OF_CONDUCT.md); a security problem goes the way
[SECURITY.md](SECURITY.md) says, not into an issue.

## How the kits relate

- **Jetpack Compose is the reference.** The KMP kit's Android side is
  Compose Material 3 Expressive (androidx `material3`), and the Flutter kit
  follows it: same components, same names, same sizes, colours, motion and
  haptics. Where Material itself has a component, both leave it as Compose
  draws it by default. The NSH kit has the same look on its two platforms.
- **The SwiftUI kit is iOS's.** It keeps the others' components, parts,
  states and haptic moments, and draws them in iOS's own style; where iOS
  has a control of its own, that is the component.
- **Each framework keeps its idiom.** Type names match across the kits
  (`M3EShellNavBar` in both); parameter names follow each framework's
  Material library (`onClick` in Compose, `onPressed` or `onTap` in
  Flutter), as Google's own Compose and Flutter Material do.
- **A change to one kit is a change to all.** Fix a bug, add a parameter or
  a component in each kit it applies to, or say in the pull request why it
  belongs to one.
- **Tokens first.** Change a value in `tokens/m3e-tokens.json`, then run
  `python3 tools/gen_tokens.py` to regenerate the kits' constants.

## Before you open a pull request

From the repository's root:

```sh
python3 tools/gen_tokens.py --check   # generated tokens are up to date
python3 tools/check_kits.py           # the kits play the same haptics
python3 tools/check_examples.py       # the example apps show every component
python3 tools/check_docs.py           # KMP KDoc; the guide, its table of the kits
```

The Flutter kit, from `flutter/`:

```sh
dart format lib test tool
flutter analyze                       # also checks every public dartdoc
flutter test
dart run tool/api_dump.dart --check   # the public API in api/
```

The KMP kit, from `kmp/`:

```sh
./gradlew :m3e-uikit:allTests :androidApp:assembleDebug \
  :sample:linkDebugFrameworkIosSimulatorArm64 :m3e-uikit:checkKotlinAbi
```

The SwiftUI kit, from the root, on a Mac with Xcode 26:

```sh
swift build && swift test
xcodebuild -scheme M3EUIKit -destination 'generic/platform=iOS Simulator' build
tools/swift_gallery.sh build
```

The NSH kit, from `nsh/example/`, with NSH 0.11.1:

```sh
nsh check && nsh build && nsh test
(cd ../../flutter && dart run tool/nsh_scheme.dart --check)   # its colours
```

CI runs all of these on every pull request.

## Tests

Test what a component does: its taps and callbacks, its states, haptics,
what it tells assistive tech, right to left, large text, reduced motion, and
each bug once fixed. One look at how it is laid out is enough: do not repeat
Compose's tokens, measure to the pixel or follow a spring frame by frame.

## Public API

- Every public declaration has documentation: dartdoc in the Flutter kit,
  KDoc with an `@param` for each parameter in the KMP kit, doc comments in
  the SwiftUI and NSH kits.
- The public API of the Flutter and KMP kits is written down (`flutter/api/` and
  `kmp/m3e-uikit/api/`). If you change it on purpose, regenerate the files
  (`dart run tool/api_dump.dart` in `flutter/`,
  `./gradlew :m3e-uikit:updateKotlinAbi` in `kmp/`)
  and commit them, so the change shows in review.
- After a release, a change that breaks callers needs a new major version.

## Performance

- KMP: `./gradlew :m3e-uikit:compileAndroidMain -Pm3e.composeReports` writes
  the Compose compiler's reports to `m3e-uikit/build/compose-reports`; every
  composable should be skippable. The Baseline Profile the AAR ships is
  `m3e-uikit/src/androidMain/baselineProfiles/baseline-prof.txt`.
- Flutter: `test/m3e_repaint_test.dart` checks that a component animating
  on every frame does not repaint the page around it; add yours there.

## The guide

The code in `docs/` is copied from tested sources: a block after
`<!-- snippet: KIT/NAME -->`, KIT being `kmp`, `flutter` or `swift`, must
equal the region `// [START NAME]` … `// [END NAME]` in
`kmp/m3e-uikit/src/commonTest/kotlin/com/m3e/uikit/docs/`,
`flutter/test/docs/` or `swift/Tests/M3EUIKitTests/Docs/`. Edit the region,
then run `python3 tools/check_docs.py --fix` to update the guide. A new
component also gets its row in the table of `docs/components.md`. After a
change to how a component looks, run `python3 tools/guide_shots.py` for its
pictures.

## Licence

The kits are under the Apache License 2.0. By contributing you agree that
your contribution is licensed under it too. Keep the licence headers of
code ported from other Apache-licensed projects.
