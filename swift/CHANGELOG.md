# Changelog

## 0.1.0 (unreleased)

The first version of the kit's iOS side: the M3E kits' components in
SwiftUI, in iOS's own style.

- **Theme:** `m3eTheme(themeMode:tint:typography:)` sets the brand colour as
  the tint (`#0B6C7E`, and `#4796A9` in dark mode, where iOS's tints
  lighten), the colour scheme, the kit's type roles in Dynamic Type styles
  (`M3ETypography`) and its colours in iOS's semantic colours
  (`M3EExtendedColors`, `M3EMetricTone`). `M3ERadius` has the shared radii
  as continuous corners.
- **Navigation:** `M3EShellNavBar` and `M3ENavBar` are the system tab bar
  (floating Liquid Glass); `M3ENavigationSuiteScaffold` becomes a
  sidebar on iPad; `M3ESpringSlideTabStack` keeps visited pages alive and
  slides between them. The app bars, the add and expandable FABs, the
  bottom sheet, the floating snack bar and the search bar are there too, as
  views or as modifiers where SwiftUI presents. `m3eOptionSheet` chooses
  one of a list from the bottom sheet.
- **Forms and rows:** `M3EFormCard`, `M3ESegmentedCardList`,
  `M3ESettingRow`, `M3EToggleRow`, `M3EInputField`, `M3EAmountField` and
  `M3EStepSliderCard`, as inset grouped rows, in a `List` or on a page.
- **Controls and states:** `M3EConfirmButton`, `m3eConfirmDialog`, the
  empty, error and inline error cards, `M3EPillSegmentedControl`, the
  selectable pills and `M3EExpandablePillTile`.
- **What iOS has no control for:** `M3ERangeSlider`, a slider with two
  knobs, and `M3ECarousel`, Material's three carousels, in iOS's style.
- **Display:** `M3ECurrencyText` (digits that roll), `M3EStatBentoCard`,
  `M3EPressableCard`, `M3ECapsuleBarChart` (its bars in Swift Charts, its
  labels by the other kits' rule), the ring and linear progress, the
  skeleton, pulse box and loading screen, `M3EStaggeredEntrance`,
  `M3EIconBadge` and `M3EDashedVerticalLine`.
  Material's own shapes stay in the other kits.
- **Haptics and labels:** `M3EHaptics` plays the four strengths with
  UIKit's feedback generators, at the other kits' moments; the kit's few
  labels are in English and Chinese. `tools/check_kits.py` keeps both alike
  across the kits.
- **Accessibility:** VoiceOver labels, values and traits as the other kits'
  semantics; Dynamic Type throughout, restacking rows at accessibility
  sizes; Reduce Motion jumps instead of animating. Progress reads as a
  progress indicator, the page skeleton as one "In progress" indicator, a
  loading confirm button says "In progress", and fields in error say
  "Invalid input". The state cards' buttons, the snack bar's action, the
  search bar's clear button and the segments take taps at least 44 points
  across. Unselected chip and segment titles are in the label colour, for
  4.5:1. The kit's own controls show iPadOS's pointer highlight.
  `M3ESearchBar`'s `onSearch` takes the keyboard's search key; only the
  floating nav bar plays a haptic on a tab change.
- **Disabled forms:** under `disabled(_:)`, the other kits' `enabled`, the
  setting and toggle rows, the fields and the search bar draw their texts
  and icons in the tertiary colour. That includes a field's error red, as
  in the other kits. The rows' badges are at half opacity, and the search
  bar's glass no longer answers a touch. The pointer highlight is off on
  every disabled control of the kit's own.
- **Guide:** `docs/` shows a SwiftUI example beside the Flutter and KMP
  ones, for theming and for each component the kit has. Each is a test in
  `swift/Tests/M3EUIKitTests/Docs/` that `swift test` renders, and
  `tools/check_docs.py` keeps the guide word for word in step with it.
