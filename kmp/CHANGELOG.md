# Changelog

## 0.1.0 (unreleased)

First release of `com.m3e.uikit:m3e-uikit`, a Material 3 Expressive UI kit
for Compose Multiplatform. On Android it is Jetpack Compose Material 3
Expressive (androidx `material3` 1.5.0); on iOS it follows Apple's native
style.

- **Theme:** `M3ETheme` is Material's own `MaterialExpressiveTheme`, with the
  expressive `MotionScheme`, and leaves Material's own shape scale and
  component looks as Compose gives them. On Android it sets the system
  bars' icons for its theme, and gives them back when it leaves. Colours
  come from the system's dynamic colour on Android, otherwise from a seed
  through Google's Kotlin Material Color Utilities (spec 2025,
  Expressive), vendored in `color/mcu/`.
  `M3EExtendedColors` adds the kit's surface ladder, fixed-role hero and
  accent cards, and a negative accent harmonized with the primary colour.
- **Official Expressive components:** the `Standard` variant of `M3ENavBar`
  is `ShortNavigationBar`; `M3EExpandableFab` is `FloatingActionButtonMenu`
  with a `ToggleFloatingActionButton`; `M3EAppLoadingScreen` shows
  `LoadingIndicator`; `M3EGappedLinearProgress` and `M3EAnimatedRingProgress`
  are Material's progress indicators; `M3EScallopedBadge` takes one of
  `MaterialShapes`.
- **The kit's own pieces:** the floating nav bar `M3EShellNavBar` with its
  draggable pill and long-press tooltips, `M3ESpringSlideTabStack` (hidden
  tabs get `LocalM3ETabActive` false, and the kit's continuous animations
  stop there), the segmented control, confirm button and dialog, currency
  text, cards, skeletons and state cards.
- **Accessibility:** each `M3EShellNavBar` item is one tab in a selectable
  group, its tooltip a long-press action; pills and `M3ECapsuleBarChart`'s
  bars are radio buttons in a group, the chart's readout a polite live
  region; a toggle row is one switch; fields and search are named by their
  labels; the confirm button keeps its name while it loads; the confirm
  dialog's message scrolls when it is long, its title is the pane title,
  and the dialog is 280 to 560dp wide; `M3EStatBentoCard` is clickable
  only with an `onClick`. Pills, the segmented control and the back button
  keep a 48dp touch target. Field placeholders and the cents
  `M3ECurrencyText` dims (`dimCents`) pass WCAG AA contrast on the kit's
  surfaces.
- **Platform:** native haptics (`VibrationEffect.Composition` on Android,
  `UIFeedbackGenerator` on iOS, 55ms throttle; the manifest declares
  `VIBRATE`) and reduced-motion detection, kept current while the app
  runs.
- **Tokens:** the kit's values (brand seed, radii, motion, easing, haptics)
  come from `tokens/m3e-tokens.json`, shared with the Flutter kit, through a
  generated internal `M3ETokens`.
