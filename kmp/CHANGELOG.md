# Changelog

## 0.1.0 (unreleased)

First release of `io.github.pennymorant:m3e-uikit`, a Material 3 Expressive UI kit
for Compose Multiplatform. On Android it is Jetpack Compose Material 3
Expressive (androidx `material3` 1.5.0). On iOS it draws the same Compose
UI for now, with iOS haptics and Reduce Motion; Apple's native style is to
come from a separate SwiftUI kit. It needs Android 13 (API 33) or later and
iOS 18 or later; the sample iOS app targets iOS 18.

- **Theme:** `M3ETheme` is Material's own `MaterialExpressiveTheme`, with the
  expressive `MotionScheme`, and leaves Material's own shape scale and
  component colours, sizes and type scale (`Typography()`) as Compose gives
  them, unless `typography` is given, such as the kit's own
  `M3EBaseTypography` (0 letter spacing, for mixed CJK and Latin text),
  which the kit's type roles always come from; all in an optional
  `fontFamily`. On Android it sets the system bars' icons for the
  newest theme on screen, and gives them back as themes leave, in any
  order. Colours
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
- **Choosing and telling:** `M3EOptionSheet` chooses one of a list, of
  Material's `SegmentedListItem`s, from the kit's bottom sheet, and
  `M3ESnackBarHost` with `SnackbarHostState.showM3ESnackBar` shows the kit's
  snack bars through Material's `SnackbarHost`, which queues, times and
  animates them.
- **A search that opens:** `M3ESearchView` puts Material's `SearchBar` and
  its expanded forms together: full screen on a phone, docked in a wide
  window.
- **Large screens:** `M3ENavigationSuiteScaffold` is Material's
  `NavigationSuiteScaffold` (from `material3-adaptive-navigation-suite`,
  which the kit now brings), with the kit's floating bar in place of
  Material's bars on a phone unless the standard variant is asked for: the
  window chooses between a bar, a bar with labels beside the icons, and the
  wide navigation rail. The Flutter kit has the same scaffold.
- **The kit's own pieces:** the floating nav bar `M3EShellNavBar` with its
  draggable pill and long-press tooltips, `M3ESpringSlideTabStack` (hidden
  tabs get `LocalM3ETabActive` false, and the kit's continuous animations
  stop there), the segmented control, confirm button and dialog, currency
  text, cards, skeletons and state cards.
- **The same components as the Flutter kit:** `M3ESelectablePillChip` (one
  pill of `M3ESelectablePillGroup`, which gains `iconOf`, `onReselect`,
  `style` and `enableHaptics`), `M3EExpandablePillTile` (on Material's
  `ListItem`), `M3EAddFab`, `M3EFormCard` and `M3EInlineErrorCard`.
  `M3EShellNavBarStyle` (`style` on `M3EShellNavBar`, `floatingStyle` on
  `M3ENavBar`) changes the floating bar's colours and sizes and turns
  dragging, haptics or the current destination's label off; its defaults
  are the bar as it was.
- **Decorative shapes:** the Flutter kit's, drawn the same, each a Compose
  `Shape`: `M3EExpressiveShapes` (ten, among them `MaterialShapes`' cookie
  and clover as `toShape()` draws them, with no opt-in),
  `M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`,
  `M3ETicketNotchBorder`, and the wavy fills `M3EWaveFillClipper` (from
  the right in right-to-left layouts) and `M3EBottomWaveFillClipper`. With
  them `M3EDashedVerticalLine`, a ticket's tear line, and
  `M3EExpressiveBadge`, a badge in any shape that pops as
  `M3EScallopedBadge` does, and also when its shape or its `pulseKey`
  changes.
- **Accessibility:** every component is checked for what screen readers
  need: each clickable element has a name, and a 48dp touch area of its
  own. A tap between two of `M3ECapsuleBarChart`'s bars picks the nearer
  one (it used to land on nothing). Each `M3EShellNavBar` item is one tab in a selectable
  group, its tooltip a long-press action; pills and `M3ECapsuleBarChart`'s
  bars are radio buttons in a group, the chart's readout a polite live
  region; a toggle row is one switch; fields and search are named by their
  labels; the confirm button keeps its name while it loads; the confirm
  dialog's message scrolls when it is long, its title is the pane title,
  and the dialog is 280 to 560dp wide; `M3EStatBentoCard` is clickable
  only with an `onClick`. Pills, the segmented control and the back button
  keep a 48dp touch target, and so does the search bar's clear button.
  Pills and segments ripple in their label's colour, as `SegmentedButton`
  does. Field placeholders and the cents
  `M3ECurrencyText` dims (`dimCents`) pass WCAG AA contrast on the kit's
  surfaces. At large font scales `M3ECurrencyText` shrinks a value that
  does not fit (`TextAutoSize`) instead of cutting digits off.
- **The app's words:** the text the kit shows or speaks on its own is in
  English, or in Chinese (simplified or traditional) when that is the
  device's language, and each piece has a parameter for the app's
  translation (`backContentDescription`, `openContentDescription` /
  `closeContentDescription`, `clearContentDescription`, `placeholder`,
  `retryLabel`, `cancelLabel`). `M3ESearchBar` shows the query the app
  keeps, so an app may reject or trim an edit.
- **Platform:** native haptics (`VibrationEffect.Composition` on Android,
  `UIFeedbackGenerator` on iOS, 55ms throttle; the manifest declares
  `VIBRATE`) and reduced-motion detection, kept current while the app
  runs.
- **Motion:** `M3ETheme` takes a `motionScheme` (Material's
  `MotionScheme.expressive()` by default) and every animation in the kit
  runs on one of its springs, as Material's own components do: the
  segmented control's corners and the add button's turn and pop on the fast
  spatial spring, an expandable tile's opening, the bar chart, the entrance
  glide and the amount's rise on the default spatial one, colours, fades
  and the slider's readout on the default effects one. Under reduced motion
  they still jump. The kit's Material buttons are Compose's Expressive ones
  (`Button(shapes = …)`, `IconButton(shapes = …)`): the confirm button, the
  confirm dialog's, the state cards' and the secondary app bar's back
  button squeeze their round corners in while pressed.
- **Keyboard and pointer:** every tappable component is reached with Tab
  and activated with Enter, and shows the ripple's state layer in its
  content colour while a mouse hovers it (8%) or it has keyboard focus
  (10%). `M3EPressableCard`, whose press is its scale, now shows those
  layers too.
- **Screen readers and large text, against the Flutter kit:** app bar, form
  card and sheet titles are headings; each chart bar says its amount; the
  step slider is named by its title and says its readout; the confirm
  button says "In progress" while loading and the page skeleton is one
  indeterminate progress node; the snack bar has Material's pane title. A
  setting row's value takes at most half the row; the chart's readout, the
  chip's label, the tile's badge, the confirm button's label and the search
  placeholder stay readable at 200%. `M3ESearchBar`'s `onSearch` takes the
  keyboard's search key. `M3EString` has `InvalidInput`, `InProgress` and
  `SnackBarPaneTitle`, Compose's own words.
- **Disabled pills and add button in Material's colours:** a disabled
  `M3ESelectablePillChip` keeps its fill, as Compose's `SegmentedButton`,
  so it still shows which pill is selected, with its label and icon in
  onSurface at 38% and its outline at 12%; a disabled `M3EAddFab` is
  Material's disabled FAB (Material Components' M3 FAB, as Compose's FAB
  has no disabled state), an onSurface 12% container with an onSurface
  38% icon. Both were drawn at half opacity, unlike the kit's other
  disabled components.
- **Disabled forms:** `M3ESettingRow`, `M3EToggleRow`, `M3EInputField`,
  `M3EAmountField` and `M3ESearchBar` take `enabled`. Disabled, they take
  no input or focus, play no haptic, and say they are disabled; a toggle
  row still says whether it is on. They are drawn in Compose's disabled
  colours (onSurface at 38%, as `ListItem` and `OutlinedTextField`): the
  rows' texts, chevron and badge, the switch, and the fields' text, label,
  placeholder, currency symbol, supporting text and icons, in error too.
  Disabled fields keep their recessed container and show no border. The
  fields' text now takes its colour from the field's colours, as
  `OutlinedTextField`'s does.
- **Performance:** the AAR carries a Baseline Profile for all of the kit's
  code, so an app built with it compiles the kit ahead of time at install.
  Every composable is skippable (`-Pm3e.composeReports` writes the Compose
  compiler's reports).
- **Tokens:** the kit's values (brand seed, radii, motion, easing, haptics)
  come from `tokens/m3e-tokens.json`, shared with the Flutter kit, through a
  generated internal `M3ETokens`.
- **Docs:** every public declaration has a KDoc, with an `@param` or
  `@property` for each parameter (`tools/check_docs.py` enforces it). The
  guide in the repository's `docs/` covers theming and every component,
  with examples that `commonTest/.../docs/` compiles and renders.
- **Fixed while documenting:** `M3EMetricTone.Neutral` is
  `onSurfaceVariant`, no longer `secondary` as `Secondary`.
  `M3EStepSliderCard` plays a haptic for each stop reached, none on a
  continuous slider (it ticked at the middle), and its readout shows the
  stops only, so it agrees with the thumb. `M3EEmptyStateCard`'s action and
  `M3EErrorStateCard`'s retry play a light haptic.
- **Fixed in review:** `M3ECapsuleBarChart`'s bars are as high as a share
  of the largest finite value, so its bar reaches the top however small the
  values (under 0.01 none did), and a NaN value draws no bar of its own
  without taking the others with it (it drew none).
- **Fixed in review:** `M3ECapsuleBarChart`'s labels are drawn whole on one
  line; when they do not all fit (31 days, or 12 months on a phone), only
  every few is drawn, and always the selected bar's. They wrapped and were
  cut to their bar's width.
- **Fixed in review:** TalkBack reads `M3EStatBentoCard`'s label, its value,
  then its trend, pressable or not; it read the trend first.
- **Fixed in review:** `M3EAmountField`'s placeholder is a zero with two
  decimals as the locale writes numbers ("0,00" in German: the
  composition's locale on Android, the region format on iOS), no longer
  always "0.00"; `M3EAmountFieldDefaults.placeholder()` gives it to an
  app's own fields.
- **Fixed in review:** `M3EStepSliderCard` tells stops apart by their
  numbers: Material's slider can name the stop its thumb is at by another
  Float (30.000002 for 30 through its accessibility action), which no
  longer plays a haptic or reaches the callback, and the callback gets
  only stops. Its readout stays in the range on a continuous slider too,
  takes the lower stop halfway between two, as the thumb, and shows a value
  that is not a number at the start instead of crashing.
