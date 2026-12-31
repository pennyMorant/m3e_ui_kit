# M3E UI Kit (Kotlin Multiplatform / Compose Multiplatform)

A Material 3 Expressive UI kit for **Android (minSdk 33 / Android 13+)** and **iOS (18+)**. On Android it is Jetpack Compose Material 3 Expressive, and it is the reference the Flutter kit follows.

Toolchain: Compose Multiplatform 1.13 (on Android, androidx `material3` 1.5.0), Kotlin 2.5, Android Gradle Plugin 9.5, Gradle 9.9, compileSdk 37.2. iOS targets: `iosArm64`, `iosSimulatorArm64` (Compose Multiplatform no longer publishes `iosX64`).

<table>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/stat_bento-material-dark.webp"><img src="../docs/images/stat_bento-material-light.webp" width="260" alt="Stat cards, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/capsule_bar_chart-material-dark.webp"><img src="../docs/images/capsule_bar_chart-material-light.webp" width="260" alt="Bar chart, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/form-material-dark.webp"><img src="../docs/images/form-material-light.webp" width="260" alt="Form, Material"></picture></td></tr>
<tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/option_sheet-material-dark.webp"><img src="../docs/images/option_sheet-material-light.webp" width="260" alt="Option sheet, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/nav_bar-material-dark.webp"><img src="../docs/images/nav_bar-material-light.webp" width="260" alt="Bottom navigation, Material"></picture></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../docs/images/confirm_dialog-material-dark.webp"><img src="../docs/images/confirm_dialog-material-light.webp" width="260" alt="Confirm dialog, Material"></picture></td></tr>
</table>

## Getting started

For theming and every component, with examples, see
[the guide](../docs/README.md).


The kit is not on a public Maven repository yet. Publish it to a folder and
point your build at it:

```bash
./gradlew :m3e-uikit:publishAllPublicationsToBuildRepository
# -> m3e-uikit/build/repo
```

```kotlin
// settings.gradle.kts
dependencyResolutionManagement {
    repositories {
        maven(url = "/path/to/m3e_ui_kit/kmp/m3e-uikit/build/repo")
        google()
        mavenCentral()
    }
}

// build.gradle.kts, in commonMain (or an Android module's dependencies)
implementation("io.github.pennymorant:m3e-uikit:0.1.0")
```

Then put your UI in `M3ETheme`. On Android, call `enableEdgeToEdge()` as
the sample's `MainActivity` does: the theme sets the system bars' icons
for its light or dark scheme, and expects the app to draw behind them.

```kotlin
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            M3ETheme { // dynamic colour on Android, the brand seed elsewhere
                Scaffold(topBar = { M3ESecondaryAppBar(title = "Settings", onBackClick = ::finish) }) {
                    // ...
                }
            }
        }
    }
}

// iOS: fun MainViewController() = ComposeUIViewController { M3ETheme { /* ... */ } }
```

`M3ETheme` takes `themeMode`, `useDynamicColor`, `seedColor`,
`schemeVariant`, `typography` and `fontFamily`. Text the kit shows or
speaks on its own (the back button's and the FAB menu's names, "Retry",
"Cancel", the search placeholder, the clear button's name) is in English,
or in Chinese, simplified or traditional, when that is the device's
language; each has a parameter for the app's own translation. The amount
field's placeholder, a zero with two decimals, is written as the locale
writes numbers ("0,00" in German).

**An app with its own haptics setting must pass it on:
`M3EHapticsConfig.enabled = hapticsOn`**, at the start and at each change. The
kit plays haptics by itself, and cannot know of the app's setting.

## Modules

- `:m3e-uikit` — Reusable Compose Multiplatform UI Kit library:
  - `color/` — `seedColorScheme` / `M3ESchemeVariant`: the seed-generated scheme (iOS, or dynamic color off), from Google's own Kotlin Material Color Utilities (spec 2025), vendored in `color/mcu/` (update with `tools/vendor_mcu.py`)
  - `theme/` — `M3ETheme` (Material's own `MaterialExpressiveTheme`, with the expressive `MotionScheme`), `M3ETokens` (internal; generated from `tokens/m3e-tokens.json` by `tools/gen_tokens.py`), `M3EExtendedColors` (4-tier surface ladder, fixed-role hero/accent cards, `negativeAccent` harmonized with primary by Material Color Utilities' `Blend`), `M3ETypography` (18 semantic roles + `tnum`), `M3ERadius`, `M3EMetricTone`
  - `platform/` — `expect`/`actual` bridges for Android 13+ Dynamic Color, 55ms throttled native haptics (`VibrationEffect.Composition` / `UIFeedbackGenerator`; the library's manifest declares the `VIBRATE` permission, so apps get it merged in), and Reduced Motion detection
  - `shell/` — `M3ENavBar` (`M3ENavBarVariant.Floating` for the kit's own bar or `Standard` for the official Material 3 Expressive `ShortNavigationBar`), `M3EShellNavBar` (floating capsule + drag/spring pill + `0.6.dp` outline; `M3EShellNavBarStyle` for its colours, sizes and switches), `M3ESpringSlideTabStack` (`stiffness=340, damping=30` unbounded spring + lazy keep-alive), `M3EShellAppBar`, `M3ESecondaryAppBar`, `M3EExpandableFab` (Material's `FloatingActionButtonMenu` with a `ToggleFloatingActionButton`), `M3ENavigationSuiteScaffold` (Material's `NavigationSuiteScaffold`, with the kit's floating bar on a phone)
  - `primitives/` — `M3ECurrencyText`, `M3EGappedLinearProgress` / `M3EAnimatedRingProgress` (Material's linear and circular progress indicators), `M3EPulseBox`, `M3EPageSkeleton`, `M3EAppLoadingScreen` (with Material's `LoadingIndicator`), `M3EIconBadge`, `M3EScallopedBadge` (in one of Material's `MaterialShapes`), `M3EPressableCard`, `M3EStatBentoCard`, `M3EStaggeredEntrance`, `M3ECapsuleBarChart`; the decorative shapes of the Flutter kit, as Compose `Shape`s: `M3EExpressiveShapes`, `M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`, `M3ETicketNotchBorder`, `M3EWaveFillClipper` / `M3EBottomWaveFillClipper` (wavy fills, for `Modifier.clip`), with `M3EExpressiveBadge` (a badge in any shape) and `M3EDashedVerticalLine` (a ticket's tear line)
  - `components/` — `M3EPillSegmentedControl`, `M3ESegmentedCardList`, `M3EConfirmDialog`, `M3EConfirmButton`, `M3ESelectablePillGroup` / `M3ESelectablePillChip`, `M3EExpandablePillTile`, `M3EAddFab`, `M3EFormCard`, `M3EEmptyStateCard`, `M3EErrorStateCard` / `M3EInlineErrorCard`, `M3EInputField`, `M3EAmountField`, `M3ESettingRow`, `M3EToggleRow`, `M3EStepSliderCard`, `M3EBottomSheet`, `M3EOptionSheet`, `M3EFloatingSnackBar`, `M3ESnackBarHost` (`showM3ESnackBar`), `M3ESearchBar`, `M3ESearchView`
- `:sample` — the 4-tab interactive showcase, shared by both apps.
- `:androidApp` — the showcase's Android app (since AGP 9 an Android app module can't also be a Kotlin Multiplatform module).
- `iosApp/` — the showcase's iOS app: an Xcode project (`iosApp.xcodeproj`) whose first build phase runs `./gradlew :sample:embedAndSignAppleFrameworkForXcode`, and the Swift sources (`iOSApp.swift`, and `ContentView.swift`, which hosts `MainViewController()` from the `M3ESampleApp` framework). Open the project in Xcode and run it on an Apple-silicon simulator, or on a device once you pick your team under Signing & Capabilities. Its `Info.plist` sets `CADisableMinimumFrameDurationOnPhone` to `true`: Compose Multiplatform's `ComposeUIViewController` checks for it and reports an error at launch without it, so an app of your own that hosts the kit needs it too.

## Build & Verify

```bash
# Tests: Android host tests (testAndroidHostTest, under Robolectric) and the
# iOS simulator. Besides unit tests, the components have Compose UI tests
# (commonTest/.../ui/), which run on both.
./gradlew :m3e-uikit:allTests

# Android debug APK (minSdk = 33)
./gradlew :androidApp:assembleDebug

# iOS Simulator Arm64 Kotlin compilation check
./gradlew :m3e-uikit:compileKotlinIosSimulatorArm64 :sample:compileKotlinIosSimulatorArm64

# The iOS app, for the simulator (Xcode runs the Gradle build itself)
xcodebuild -project iosApp/iosApp.xcodeproj -scheme iosApp \
  -destination 'generic/platform=iOS Simulator' build
```

## Publishing

`:m3e-uikit` has Maven coordinates `io.github.pennymorant:m3e-uikit:0.1.0` (plus one
artifact per target: `-android`, `-iosarm64`, `-iossimulatorarm64`), with an
Apache-2.0 POM. To see exactly what would be published:

```bash
./gradlew :m3e-uikit:publishAllPublicationsToBuildRepository
# -> m3e-uikit/build/repo/io/github/pennymorant/...
```

The group is `io.github.pennymorant`, a namespace Maven Central verifies
through the GitHub account; the Kotlin packages are `com.m3e.uikit`. Every
artifact has sources and javadoc jars and a POM with the project's URL,
licence and SCM. A `v*` tag runs `.github/workflows/release.yml`, which
signs them and publishes with `publishAndReleaseToMavenCentral`; its header
lists the secrets it needs.
