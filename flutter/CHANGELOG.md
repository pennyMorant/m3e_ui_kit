# Changelog

## 0.1.0 (unreleased)

First release of `m3e_ui_kit`, a Material 3 Expressive UI kit for Flutter
built on `material_ui`. It follows the KMP kit's Android side, which is
Jetpack Compose Material 3 Expressive (androidx `material3` 1.5.0).

- **Theme:** `M3ETheme.light`/`dark`/`build`. On Android 12+ colours come
  from the system's dynamic colour, read by the kit's Android plugin the way
  Compose reads it; otherwise from a seed through the kit's Dart port of
  Google's Material Color Utilities (spec 2025, Expressive), tested colour for
  colour against the KMP kit. `M3EColorSchemeX` adds the kit's surface
  ladder, fixed-role hero and accent cards, and a negative accent harmonized
  with the primary colour. Material's own widgets look as Compose draws
  them by default: the theme sets Compose's values only where Flutter's
  default differs (ripple, the Expressive typography, 64dp app bars,
  buttons, dialogs, sheets, sliders, snackbars, tooltips), and leaves page
  transitions to each platform. Progress indicators take their Expressive
  look. App bars draw the system bars edge to edge, as `enableEdgeToEdge()`
  does, with icons for the theme. A seed's scheme is built once and reused.
- **Official Expressive components, ported from Compose:**
  `M3EShortNavigationBar` (`ShortNavigationBar`, the `standard` variant of
  `M3ENavBar`) and `M3EFabMenu`, `M3EFabMenuItem` and `M3EToggleFab`
  (`FloatingActionButtonMenu` and its parts, behind `M3EFloatingFabMenu`).
  `M3EGappedLinearProgress` draws as Compose's `LinearProgressIndicator`
  and moves on its progress spring, and `M3EScallopedBadge` takes one of
  `MaterialShapes`.
- **The kit's own pieces:** the floating nav bar `ExpressiveFloatingNavBar`
  with its draggable pill, the spring tab stack (tabs built on first
  visit), the segmented control, selectable pills, confirm button and
  dialog, app bars, input decoration, currency text, card lists, skeletons
  and state widgets. They follow the KMP kit's look and behaviour.
- **Accessibility,** as Compose's components report it: the floating nav
  bar's items are tabs in a tab bar; selectable pills are radio buttons in
  a group; the confirm button keeps its name while it loads; the confirm
  dialog's message scrolls when it is long and the dialog is 280 to 560dp
  wide; the add FAB is a button named by its tooltip; an expandable tile
  reports whether it is expanded. Pills, the segmented control and the
  back button keep a 48dp touch target (following `MaterialTapTargetSize`).
  Field hints and the cents `M3ECurrencyText` dims (`dimCents`) pass WCAG
  AA contrast on the kit's surfaces.
- **Platform:** `M3EHaptics`, played on Android by the plugin as the KMP kit
  plays them (`VibrationEffect.Composition`, 55ms throttle; the plugin's
  manifest declares `VIBRATE`), elsewhere by Flutter's `HapticFeedback`.
  `m3eReducedMotionOf` honours Android's Remove animations and iOS's Reduce
  Motion; `M3EColorTween` animates colours in Oklab, as Compose does.
- **Tokens:** the kit's values (brand seed, radii, motion, easing, haptics)
  come from `tokens/m3e-tokens.json`, shared with the KMP kit, through a
  generated `M3ETokens` that the package does not export.
