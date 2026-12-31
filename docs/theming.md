# Theming

The Flutter and KMP kits are built on Material 3: set the kit's theme at
the root of the app, and Material's own components and the kit's take their
colours, type and shapes from it. The SwiftUI kit is in iOS's own style: its
theme sets the app's tint and colour scheme, and its components take iOS's
semantic colours and Dynamic Type text styles. Each example below is shown
for each kit that has it; the Compose ones are for the KMP kit
(`com.m3e.uikit`), the Dart ones for the Flutter kit (`package:m3e_ui_kit`),
the Swift ones for the SwiftUI kit (`import M3EUIKit`).

- [Set up the theme](#set-up-the-theme)
- [An app still on `flutter/material.dart`](#an-app-still-on-fluttermaterialdart)
- [Colours](#colours)
- [The kit's extra colour roles](#the-kits-extra-colour-roles)
- [Type](#type)
- [Corner radii](#corner-radii)
- [Motion](#motion)
- [Haptics](#haptics)

## Set up the theme

**Compose.** Wrap the app in `M3ETheme`. It provides `MaterialTheme` (colour
scheme, Compose's type scale and the expressive motion) and the kit's own
tokens, which `M3EThemeTokens` reads.

<!-- snippet: kmp/theme_app -->
```kotlin
@Composable
fun MyApp() {
    M3ETheme {
        Scaffold(topBar = { M3EShellAppBar(title = "Overview") }) { padding ->
            Text("Hello", Modifier.padding(padding))
        }
    }
}
```

**Flutter.** `M3ETheme.light()` and `M3ETheme.dark()` return the
`ThemeData` for `MaterialApp`. `M3EDynamicColor.load()` reads the system's
dynamic colours once, before `runApp`; without it the theme generates its
colours from the seed. Off Android it does nothing.

<!-- snippet: flutter/theme_app -->
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await M3EDynamicColor.load(); // the system's dynamic colours; no-op off Android
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: M3ETheme.light(),
      darkTheme: M3ETheme.dark(),
      home: const Scaffold(
        appBar: M3EShellAppBar(title: 'Overview'),
        body: Text('Hello'),
      ),
    );
  }
}
```

**SwiftUI.** Apply `m3eTheme()` once, at the root of the app: on the view
in its `WindowGroup`, or in the root view, as here. It makes the brand
colour the app's tint, as an iOS app's accent colour is used, sets the
colour scheme, and puts the kit's type roles (`M3ETypography`) and colours
(`M3EExtendedColors`) in the environment.

<!-- snippet: swift/theme_app -->
```swift
struct ContentView: View {
    var body: some View {
        NavigationStack {
            Text("Hello")
                .m3eShellAppBar("Overview")
        }
        .m3eTheme() // the brand tint, light or dark as the system is
    }
}
```

## An app still on `flutter/material.dart`

Flutter only. The kit is built on `package:material_ui`, whose `ThemeData`
and `MaterialLocalizations` are other types than those of
`package:flutter/material.dart`. An app that has not migrated can still use
the kit's widgets, page by page: `M3ELegacyMaterialBridge` gives them a kit
theme in the app's own colour scheme, and Material's strings in the app's
language. Put it in `MaterialApp.builder`, above the navigator, so dialogs
and sheets find it too.

<!-- snippet: flutter/legacy_bridge -->
```dart
import 'package:flutter/material.dart';
import 'package:m3e_ui_kit/legacy_material.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';

class MyLegacyApp extends StatelessWidget {
  const MyLegacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6750A4)),
      builder: (context, child) => M3ELegacyMaterialBridge(child: child!),
      home: const Scaffold(
        appBar: M3ESecondaryAppBar(title: 'Budgets'),
        body: Text('Hello'),
      ),
    );
  }
}
```

- Leave `material_ui` out of the app's pubspec until it migrates. With it as
  a direct dependency, `flutter gen-l10n` writes `material_ui`'s delegates
  into `AppLocalizations.localizationsDelegates`, and the app's own widgets
  lose their translations and date formats.
- Widget tests that pump a page alone need the bridge around it as well:
  some of the kit's widgets need its localizations.
- An `InkWell` of the old library in one of the kit's cards needs a
  `Material(type: MaterialType.transparency)` of the old library around it,
  or its ripple is drawn behind the card.

## Colours

The Flutter and KMP kits pick the colour scheme the same way:

1. **The system's dynamic colours**, on Android: Android 12 and later in the
   Flutter kit; every Android version the KMP kit supports (it needs
   Android 13). They are read as Compose's `dynamicLightColorScheme` and
   `dynamicDarkColorScheme` read them, so a Flutter app and a Compose app on
   the same phone get the same colours.
2. **Otherwise, a scheme generated from `seedColor`**: on iOS, on Android
   with `useDynamicColor` off, and in the Flutter kit on any other platform.
   Both kits use Google's Material Color Utilities (spec 2025; the KMP kit
   vendors the Kotlin code, the Flutter kit has a Dart port of it), so one
   seed gives the same colours in both. The default seed is `0xFF0B6C7E`
   and the default variant is Expressive.

The SwiftUI kit builds no colour scheme: it keeps iOS's semantic colours
(grouped backgrounds, labels, separators, system red) and takes the brand
colour as the tint. The default tint is the same seed, `#0B6C7E`, and
`#4796A9` in dark mode, as iOS's own tints lighten in the dark.

To choose the mode, the seed or the variant (in SwiftUI, the mode and the
tint):

<!-- snippet: kmp/theme_options -->
```kotlin
M3ETheme(
    themeMode = M3EThemeMode.Dark, // Light, Dark, or System (the default)
    useDynamicColor = false, // true (the default): the system's dynamic colours on Android
    seedColor = Color(0xFF6750A4), // the scheme is generated from this when not dynamic
    schemeVariant = M3ESchemeVariant.TonalSpot, // Expressive is the default
) {
    Text("Themed")
}
```

<!-- snippet: flutter/theme_options -->
```dart
// Without dynamic colour, the scheme is generated from the seed.
const seed = Color(0xFF6750A4);
final app = MaterialApp(
  themeMode: ThemeMode.dark, // light, dark, or system (the default)
  theme: M3ETheme.light(
    seedColor: seed,
    // The default, true, takes the system's dynamic colours on Android 12+.
    useDynamicColor: false,
    // The default is expressive.
    schemeVariant: DynamicSchemeVariant.tonalSpot,
  ),
  darkTheme: M3ETheme.dark(
    seedColor: seed,
    useDynamicColor: false,
    schemeVariant: DynamicSchemeVariant.tonalSpot,
  ),
  home: const Text('Themed'),
);
```

<!-- snippet: swift/theme_options -->
```swift
// A tint of your own should adapt to dark mode too, as an asset
// catalog colour with a dark appearance does.
let purple = M3ETheme.adaptive(
    light: Color(red: 0.40, green: 0.31, blue: 0.64),
    dark: Color(red: 0.82, green: 0.74, blue: 1)
)
Text("Themed")
    .m3eTheme(
        themeMode: .dark, // .light, .dark, or .system (the default)
        tint: purple // the kit's brand colour by default
    )
```

`fontFamily` sets the font of every text style, the kit's and Material's.
Without it, the kit's text is in the platform's font (Compose's
`FontFamily.SansSerif`, Material's default font in Flutter), its button
labels too. This holds even when you give Material's components a type
scale with another font (`typography` in Compose, `textTheme` in Flutter).

To get a generated scheme without a theme (for a palette preview, say), call
`seedColorScheme` yourself:

<!-- snippet: kmp/seed_scheme -->
```kotlin
val scheme = seedColorScheme(seedColor = Color(0xFF6750A4), isDark = false)
```

<!-- snippet: flutter/seed_scheme -->
```dart
final scheme = seedColorScheme(
  seedColor: const Color(0xFF6750A4),
  brightness: Brightness.light,
);
```

## The kit's extra colour roles

Next to Material's roles, the kit names a few surfaces of its own. They are
all derived from the current scheme, so they follow dynamic colour and dark
mode.

| Role | Use | Light | Dark |
|---|---|---|---|
| `scaffoldBg` | page canvas | `surface` | `surface` |
| `navigationBg` | navigation bars | `surfaceContainer` | `surfaceContainer` |
| `tintedCardColor` | the kit's cards | `surfaceContainer` | `surfaceContainer` |
| `insetSurfaceColor` | fields and tiles inside a card | `surfaceContainerHigh` | `surfaceContainerHigh` |
| `heroSurface` / `onHeroSurface` | the page's main card | `primaryFixed` / `onPrimaryFixed` | `surfaceContainerHigh` / `onSurface` |
| `accentCardSurface` / `onAccentCardSurface` | a second, accented card | `tertiaryFixed` / `onTertiaryFixed` | `surfaceContainer` / `onSurface` |
| `subtleOutline` | hairline borders | `outlineVariant` at 45% | `outlineVariant` at 25% |
| `negativeAccent` / `onNegativeAccent` | deficits and overspending (not errors) | `error` harmonized toward `primary`, as Material Components for Android harmonizes a custom colour | same |
| `negativeWash` | a tint of `negativeAccent` for backgrounds | 16% | 10% |
| `negativeTrack` | a progress track for a deficit | 24% | 22% |

In Compose, read them from `M3EThemeTokens.extendedColors`; in Flutter they
are getters on `ColorScheme` (the `M3EColorSchemeX` extension):

<!-- snippet: kmp/extended_colors -->
```kotlin
val colors = M3EThemeTokens.extendedColors
Surface(
    color = colors.heroSurface,
    contentColor = colors.onHeroSurface,
    shape = M3ERadius.cardShape,
) {
    Text("This month", Modifier.padding(16.dp))
}
```

<!-- snippet: flutter/extended_colors -->
```dart
final colors = Theme.of(context).colorScheme; // the kit's roles extend it
return Material(
  color: colors.heroSurface,
  shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Text('This month', style: TextStyle(color: colors.onHeroSurface)),
  ),
);
```

In SwiftUI they are in the environment, `@Environment(\.m3eColors)`: the
same roles in iOS's colours and the theme's tint, each adapting to light and
dark by itself. `scaffoldBg` is the grouped background, `heroSurface` the
tint (with white on it), `negativeAccent` iOS's red; `cardColor` is a card
on the page, and `accent(_:)` the colour of a figure's tone.

<!-- snippet: swift/extended_colors -->
```swift
@Environment(\.m3eColors) private var colors

var body: some View {
    Text("This month")
        .padding(16)
        .foregroundStyle(colors.onHeroSurface)
        .background(colors.heroSurface, in: M3ERadius.cardShape)
}
```

## Type

Material's components keep the framework's own Material 3 type scale,
Compose's `Typography()` (in Flutter, its Material 3 Expressive
`Typography`, which has the same sizes, weights and letter spacing).

The kit's own components use the kit's scale: Material's sizes, some
weights heavier, and no letter spacing, which suits text that mixes CJK and
Latin. In Compose it is `M3EBaseTypography`; in Flutter, `M3ETextTheme`. To
give Material's components the same scale:

<!-- snippet: kmp/kit_type_scale -->
```kotlin
// Material's components in the kit's scale too, as the kit's own are.
M3ETheme(typography = M3EBaseTypography) {
    Text("Themed", style = MaterialTheme.typography.bodyLarge)
}
```

<!-- snippet: flutter/kit_type_scale -->
```dart
// Material's widgets in the kit's scale too, as the kit's own are.
final app = MaterialApp(
  theme: M3ETheme.light(textTheme: M3ETextTheme.build()),
  darkTheme: M3ETheme.dark(textTheme: M3ETextTheme.build()),
  home: const Text('Themed'),
);
```

On top of the kit's scale the kit names 18 roles (`M3ETypography`). The
metric roles use tabular figures, so digits line up and do not shift as they
change.

| Role | Use | Style |
|---|---|---|
| `pageTitle` | top-level page titles | `headlineMedium`, 28/36 bold |
| `secondaryPageTitle` | secondary screen and dialog titles | `titleLarge`, 22/28 semibold |
| `amountInput` | the amount being typed | `displaySmall`, 36/44 bold, tabular |
| `heroMetric` | a hero card's main figure | `headlineLarge`, 32/40 bold, tabular |
| `featuredMetric` | a featured figure | `headlineMedium`, 28/36 bold, tabular |
| `supportingMetric` | a tile's figure | `headlineSmall`, 24/32 bold, tabular |
| `sectionTitle` | section headers, sheet titles | `titleMedium` at 18/24 semibold |
| `cardTitle` | card titles | `titleMedium`, 16/24 semibold |
| `compactMetric` | small readouts | `titleMedium`, 16/24 semibold, tabular |
| `listTitle` | list row titles | `titleSmall`, 14/20 semibold |
| `prominentBody` | larger body text | `bodyLarge`, 16/24 |
| `body` | body text | `bodyMedium`, 14/20 |
| `supporting` | supporting text, subtitles | `bodySmall`, 12/16 |
| `label` | labels | `labelLarge`, 14/20 semibold |
| `supportingLabel` | field labels, captions | `labelMedium`, 12/16 semibold |
| `chipLabel` | chip and bar labels | `labelSmall`, 11/16 semibold |
| `segmentLabel` | segmented control and nav bar labels | `labelMedium`, 12/16 semibold |
| `actionLabel` | button labels | `labelLarge`, 14/20 semibold |

Sizes are font size / line height in sp (Compose) or logical pixels
(Flutter).

<!-- snippet: kmp/typography -->
```kotlin
val type = M3EThemeTokens.typography
Column {
    Text("Overview", style = type.pageTitle)
    Text("Groceries", style = type.listTitle)
    Text("12 entries", style = type.supporting)
    Text("Material's own styles work too", style = MaterialTheme.typography.bodyMedium)
}
```

<!-- snippet: flutter/typography -->
```dart
final type = context.m3eTypography;
return Column(
  children: [
    Text('Overview', style: type.pageTitle),
    Text('Groceries', style: type.listTitle),
    Text('12 entries', style: type.supporting),
    Text(
      "Material's own styles work too",
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  ],
);
```

The SwiftUI kit has the same 18 roles (`M3ETypography`), each in one of
iOS's Dynamic Type text styles rather than at the sizes above, so text
follows the reader's text size, as all iOS text does; its figures are in the
rounded design with monospaced digits. Read them from the environment,
`@Environment(\.m3eTypography)`; `m3eTheme(typography:)` sets another font
for any role.

<!-- snippet: swift/typography -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    VStack(alignment: .leading) {
        Text("Overview").font(type.pageTitle)
        Text("Groceries").font(type.listTitle)
        Text("12 entries").font(type.supporting)
        Text("iOS's own styles work too").font(.body)
    }
}
```

## Corner radii

`M3ERadius` holds the kit's six corner radii: `dialog` 28, `card` 24,
`tile` 18, `subCard` 16, `control` 12 and `pill` (fully round). In Compose
each is a `Dp` with a matching `Shape` (`cardShape`, …); in Flutter each is
a `double` with a matching `BorderRadius` (`cardBorder`, …). In SwiftUI
there is no `pill` (SwiftUI's `Capsule` is one); the others are `CGFloat`s,
and the card, tile, sub-card and control radii have a matching
`RoundedRectangle` with iOS's continuous corners (`cardShape`, …).

<!-- snippet: kmp/radius -->
```kotlin
Card(shape = M3ERadius.cardShape) {
    Box(
        Modifier
            .padding(16.dp)
            .size(40.dp)
            .clip(M3ERadius.controlShape)
            .background(MaterialTheme.colorScheme.primaryContainer),
    )
}
```

<!-- snippet: flutter/radius -->
```dart
return Card(
  shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: M3ERadius.controlBorder,
      ),
      child: const SizedBox.square(dimension: 40),
    ),
  ),
);
```

<!-- snippet: swift/radius -->
```swift
M3ERadius.controlShape
    .fill(.tint)
    .frame(width: 40, height: 40)
    .padding(16)
    .background(.fill.tertiary, in: M3ERadius.cardShape)
```

The Flutter kit also has `M3EShape`, the corners of surfaces joined into one
group (28 outside, 6 where two meet), and `M3EShape.segmentedListRadius` for
the item at an index.

## Motion

The kit's components move on the springs of Material's motion scheme, as
Compose's own components do. It has six: fast, default and slow, each
spatial (for where things are, how big and what shape: it may overshoot a
little) and effects (for colour and opacity: it never does). `M3ETheme`
uses Material's expressive scheme unless given another, such as the calmer
standard one. In Compose it is Material's `MotionScheme`; in Flutter,
`M3EMotionScheme`, a theme extension that `M3EMotionScheme.of(context)`
reads. The SwiftUI kit moves on iOS's own springs.

<!-- snippet: kmp/motion_scheme -->
```kotlin
// Calmer motion: Material's standard springs instead of the expressive ones.
M3ETheme(motionScheme = MotionScheme.standard()) {
    Text("Themed")
}
```

<!-- snippet: flutter/motion_scheme -->
```dart
// Calmer motion: Material's standard springs instead of the expressive ones.
final app = MaterialApp(
  theme: M3ETheme.light(motionScheme: M3EMotionScheme.standard),
  darkTheme: M3ETheme.dark(motionScheme: M3EMotionScheme.standard),
  home: const Text('Themed'),
);
```

The kit's own animations jump to their end when the system asks for less
motion: Android's "Remove animations" or iOS's Reduce Motion. Ask the same
question for your own:

<!-- snippet: kmp/reduced_motion -->
```kotlin
val reduceMotion = rememberReducedMotionEnabled()
val scale by animateFloatAsState(
    targetValue = if (selected) 1.1f else 1f,
    animationSpec = if (reduceMotion) snap() else MaterialTheme.motionScheme.fastSpatialSpec(),
)
Icon(Icons.Rounded.Star, contentDescription = null, modifier = Modifier.scale(scale))
```

<!-- snippet: flutter/reduced_motion -->
```dart
final reduceMotion = m3eReducedMotionOf(context);
return AnimatedScale(
  scale: selected ? 1.1 : 1,
  duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
  curve: M3EEasing.easeOutCubic,
  child: const Icon(Icons.star_rounded),
);
```

<!-- snippet: swift/reduced_motion -->
```swift
@Environment(\.accessibilityReduceMotion) private var reduceMotion

var body: some View {
    Image(systemName: "star.fill")
        .scaleEffect(isSelected ? 1.1 : 1)
        .animation(reduceMotion ? nil : .spring, value: isSelected)
}
```

The Flutter kit also has `M3EEasing` (Compose's easing curves, with their
exact control points) and `M3EColorTween`, which blends colours in Oklab as
Compose's `animateColorAsState` does.

## Haptics

The kit plays four haptics: `selection`, `light`, `medium` and `heavy`. On
Android both kits play the same `VibrationEffect` primitives at the same
strengths, falling back to `HapticFeedbackConstants` where the vibrator
lacks them. On iOS the KMP kit and the SwiftUI kit use UIKit's feedback
generators, and the Flutter kit Flutter's `HapticFeedback`. A haptic closer
than 55 ms to the last one is dropped, so a fast drag does not buzz (the
Flutter kit and the SwiftUI kit keep one clock for the app, the KMP kit one
per `rememberM3EHaptics()` call).

Play them in your own controls:

<!-- snippet: kmp/haptics -->
```kotlin
val haptics = rememberM3EHaptics()
Button(onClick = {
    haptics.lightImpact()
    save()
}) {
    Text("Save")
}
```

<!-- snippet: flutter/haptics -->
```dart
return FilledButton(
  onPressed: () {
    M3EHaptics.lightImpact();
    save();
  },
  child: const Text('Save'),
);
```

<!-- snippet: swift/haptics -->
```swift
Button("Save") {
    M3EHaptics.shared.lightImpact()
    save()
}
```

One switch turns all of them off, for a setting in the app. **If your app has
such a setting, give it to the kit too**, at the start and at each change: the
kit cannot know of it, and goes on playing its own. In NSH it is
`M3EHaptics.enabled = hapticsOn`.

<!-- snippet: kmp/haptics_setting -->
```kotlin
M3EHapticsConfig.enabled = hapticsOn // false silences every haptic the kit plays
```

<!-- snippet: flutter/haptics_setting -->
```dart
M3EHaptics.enabled = hapticsOn; // false silences every haptic the kit plays
```

<!-- snippet: swift/haptics_setting -->
```swift
M3EHaptics.shared.isEnabled = hapticsOn // false silences every haptic the kit plays
```
