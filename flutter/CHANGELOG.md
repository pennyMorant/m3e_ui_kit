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
  with the primary colour. Material's own widgets take Compose's colours,
  shapes and sizes by default: the theme sets Compose's values only where
  Flutter's default differs (ripple, 64dp app bars, buttons, dialogs,
  sheets, sliders, disabled switches, snackbars, tooltips, the date
  picker's outlined text input), and leaves page transitions to each platform. Their text keeps
  Flutter's Material 3 Expressive type scale (Compose's `Typography()`)
  unless `textTheme` is given, such as the kit's own `M3ETextTheme` (0
  letter spacing, for mixed CJK and Latin text), which the kit's type roles
  always come from, as in the KMP kit. Text fields are filled, as Compose's `TextField`; one with
  an `OutlineInputBorder` needs `filled: false`, as `OutlinedTextField`.
  Progress indicators take their Expressive look. App bars draw the system
  bars edge to edge, as `enableEdgeToEdge()` does, with icons for the
  theme. A seed's scheme is built once and reused.
- **Apps still on `package:flutter/material.dart`:**
  `M3ELegacyMaterialBridge`, in the library
  `package:m3e_ui_kit/legacy_material.dart`, gives the kit's widgets such an
  app's colours and language, so it can take the kit page by page.
- **Official Expressive components, ported from Compose:**
  `M3EShortNavigationBar` (`ShortNavigationBar`, the `standard` variant of
  `M3ENavBar`) and `M3EFabMenu`, `M3EFabMenuItem` and `M3EToggleFab`
  (`FloatingActionButtonMenu` and its parts, behind `M3EExpandableFab`).
  `M3EGappedLinearProgress` draws as Compose's `LinearProgressIndicator`
  and moves on its progress spring, and `M3EScallopedBadge` takes one of
  `MaterialShapes`.
- **More of Compose's Expressive components, ported from its source:**
  the toggle buttons (`M3EToggleButton` and its elevated, tonal and
  outlined kinds), `M3EButtonGroup` (with connected groups' shapes),
  `M3ESplitButtonLayout` and its buttons, Material's top app bars
  (`M3ETopAppBar`, and `M3EMediumFlexibleTopAppBar` and
  `M3ELargeFlexibleTopAppBar` as slivers that collapse with the page) with
  `M3EAppBarRow` and `M3EAppBarColumn` for their actions, the floating
  toolbars
  (`M3EHorizontalFloatingToolbar`, `M3EVerticalFloatingToolbar`, with a
  FAB and the exit-always scroll behaviour), `M3EWideNavigationRail` and
  `M3EModalWideNavigationRail`, `M3EVerticalDragHandle`, and the wavy
  progress indicators (`M3ELinearWavyProgressIndicator`,
  `M3ECircularWavyProgressIndicator`). Each keeps Compose's sizes, colour
  roles, springs and semantics, mirrors in right-to-left layouts, and jumps
  to its end under reduced motion. Their few labels are Compose's own, in
  English and Chinese. Where Compose's floating toolbar settles a drag or a
  fling the wrong way, the port settles it the way the user moved it.
- **Menus:** `M3EDropdownMenu`, `M3EDropdownMenuGroup`,
  `M3EDropdownMenuItem` and `M3EDropdownMenuLabel`, ports of Compose's
  Expressive menus: groups, selectable and checkable items, the vibrant
  colours, and Compose's placement and springs.
- **Tabs, pull to refresh and radio buttons:** `M3ETabRow`, a port of
  Compose's `PrimaryTabRow`, `SecondaryTabRow` and their scrollable forms
  that works with a `TabController`; `M3EPullToRefreshBox`, a port of
  `PullToRefreshBox` with its arrow or the Expressive loading indicator;
  and `M3ERadioButton`, a `Radio` at Compose's size.
- **Swipe to dismiss, sliders and rich tooltips:** `M3ESwipeToDismissBox`,
  a port of Compose's `SwipeToDismissBox` that can also close the gap it
  leaves; `M3ESlider`, centred or vertical and in any of Material's track
  sizes, which Flutter's `Slider` can't be; and `M3ERichTooltip`, a port of
  `RichTooltip` with its caret and placement.
- **A bottom sheet that stays:** `M3EBottomSheetScaffold`, a port of
  Compose's `BottomSheetScaffold`: a sheet that peeks out from the bottom
  edge and is dragged, by its list too, to show all of it.
- **A search that opens, and carousels:** `M3ESearchView`, a port of
  Compose's `SearchBar` with its contained full-screen search, and in a wide
  window the docked one; and `M3ECarousel`, Compose's multi-browse, hero and
  uncontained carousels with their sizes, which `CarouselView`'s weights
  can't give.
- **`M3EFabMenuLocation`** puts the FAB menu in a `Scaffold`'s floating
  action button slot without a second margin.
- **List items:** `M3EListItem` and `M3ESegmentedListItem`, ports of
  Compose's Expressive `ListItem` and `SegmentedListItem`: plain,
  clickable, selectable and checkable, with their shapes, colours, heights
  and springs. `showM3EOptionSheet` chooses one of a list from the kit's
  bottom sheet, and `M3ESnackBarHost` with `showM3ESnackBar` queues, times
  and animates the kit's snack bars as Compose's `SnackbarHost`.
- **Large screens:** `M3ENavigationSuiteScaffold` chooses the navigation
  for the window as Compose's `NavigationSuiteScaffold` does: the floating
  bar (or Material's, with the standard variant) on a phone, a bar with
  labels beside the icons on a wide, short window or a half-open foldable,
  and the wide navigation rail otherwise. The KMP kit has the same
  scaffold.
- **`M3EExpandablePillTile`'s header** is Compose's clickable `ListItem`,
  as in the KMP kit, rather than a `ListTile`: its padding (16 at the
  sides, 10 above and below), 12 between the badge, the title and the
  trailing pill, its height, and its shape, which rounds from 4 to 16 when
  pressed or focused and to 12 under a mouse, with the ripple clipped to it.
- **The kit's own pieces:** the floating nav bar `M3EShellNavBar`
  with its draggable pill, the spring tab stack (tabs built on first
  visit), the segmented control, selectable pills, confirm button and
  dialog, app bars, input decoration, currency text, card lists, skeletons
  and state widgets. They follow the KMP kit's look and behaviour.
- **The same components as the KMP kit:** `M3EStatBentoCard` (with
  `M3EMetricTone`), `M3ECapsuleBarChart` (with `M3EBarDatum`),
  `M3EAnimatedRingProgress` (drawn as Compose's circular indicator),
  `M3EStaggeredEntrance`, `M3EPressableCard`, `M3EPulseBox`,
  `M3ESearchBar`, `M3EStepSliderCard`, `M3ESettingRow`, `M3EToggleRow`,
  `M3EInputField`, `M3EAmountField`, `showM3EBottomSheet`,
  `M3EFloatingSnackBar` and `M3EAppLoadingScreen`.
  Each keeps Flutter's idiom (`onPressed`, `onChanged`, `child`, a `show…`
  function for the sheet, `Slider`'s `divisions` for the step slider).
- **Accessibility:** every component meets Flutter's guidelines (48dp and
  44pt tap targets, a label on each, text contrast of WCAG AA), in light
  and dark. As Compose's components report it: the floating nav
  bar's items are tabs in a tab bar; selectable pills are radio buttons in
  a group; the confirm button keeps its name while it loads; the confirm
  dialog's message scrolls when it is long and the dialog is 280 to 560dp
  wide; the add FAB is a button named by its tooltip; an expandable tile
  reports whether it is expanded. Pills, the segmented control and the
  back button keep a 48dp touch target (following `MaterialTapTargetSize`);
  pills and segments ripple in their label's colour, as `SegmentedButton`.
  A screen reader's long press on a nav bar item shows its tooltip.
  Field hints and the cents `M3ECurrencyText` dims (`dimCents`) pass WCAG
  AA contrast on the kit's surfaces. At large text scales
  `M3ECurrencyText` scales a value that does not fit down instead of
  cutting digits off, as the KMP kit does.
- **The app's words:** the back button is named by `MaterialLocalizations`
  (`backButtonTooltip`) unless `backSemanticLabel` says otherwise. The FAB
  menu's names (`openSemanticLabel`, `closeSemanticLabel`) and the search
  bar's placeholder and clear button (`hintText`, `clearSemanticLabel`) are
  in English, or in Chinese (simplified or traditional) when that is the
  app's language, until the app passes its own; the other text the kit
  shows on its own has parameters for the app's translation.
  `M3ECurrencyText` sits at the start side in right-to-left layouts.
- **Platform:** `M3EHaptics`, played on Android by the plugin as the KMP kit
  plays them (`VibrationEffect.Composition`, 55ms throttle; the plugin's
  manifest declares `VIBRATE`), elsewhere by Flutter's `HapticFeedback`.
  `m3eReducedMotionOf` honours Android's Remove animations and iOS's Reduce
  Motion; `M3EColorTween` animates colours in Oklab, as Compose does.
- **Motion:** `M3EMotionScheme` is Compose's `MotionScheme` as a theme
  extension: its six springs (fast, default and slow; spatial for where
  things are and how big, effects for colour and opacity) in an
  `expressive` and a `standard` scheme, with Material's values.
  `M3ETheme.light`/`dark`/`build` take one (`motionScheme`, expressive by
  default). Every animation in the kit, the ported components' and the
  kit's own, runs on the scheme's spring the KMP component runs on: the
  segmented control's corners and the add button's turn and pop on the fast
  spatial one, an expandable tile's opening, the bar chart, the entrance
  glide and the amount's rise on the default spatial one, colours, fades
  and the slider's readout on the default effects one.
  `M3EFloatingToolbarDefaults.animationSpec` and
  `M3ETopAppBarDefaults.snapAnimationSpring` read it from a `BuildContext`,
  and a toolbar's `animationSpec` and `exitAlways`'s `snapAnimationSpec`
  are the theme's unless given. Under reduced motion they still jump.
  The kit's Material buttons (the confirm button, the confirm dialog's,
  the state cards' and the secondary app bar's back button) squeeze their
  round corners in while pressed, as Compose's Expressive buttons
  (`Button(shapes = …)`) do: to 12dp for the 52dp confirm button, 8dp for
  the others.
- **Keyboard and pointer:** every tappable component is reached with Tab
  and activated with Enter or Space, and shows Compose's ripple state layer
  in its content colour while a mouse hovers it (8%) or it has keyboard
  focus (10%), not Flutter's 4% and 12% of black. `M3EPressableCard`, whose
  press is its scale, now shows those layers too.
- **Screen readers and large text, against the KMP kit:** card, list and
  sheet titles are headings; each chart bar says its amount; the step
  slider is named by its title and says its readout; the confirm button
  says "In progress" while loading, the page skeleton is one "In progress"
  node and the linear progress a node of its own; the confirm dialog is
  announced by its title; the expandable tile's options sit beside its
  header; the add FAB's tooltip opens with a screen reader's long press and
  its vibration follows `M3EHaptics.enabled`. A setting row's value takes at
  most half the row; the chart's readout keeps its amount beside a long
  label; app bar titles scale with the page's text, as Compose's.
  `M3EFormCard` is a `Material`, so ink on it shows. Progress past its end
  is full. `M3EErrorStateCard` no longer centres itself with a margin, and
  both error cards' `retryLabel` defaults to the kit's "Retry".
  `M3ESearchBar.onSearch` takes the keyboard's search key;
  `showM3EBottomSheet` opens on the root navigator unless
  `useRootNavigator` is false. `M3EString` has `invalidInput`,
  `inProgress` and `snackBarPaneTitle`, Compose's own words.
- **One font for the kit's text:** without `fontFamily`, the kit's type
  roles are in the platform's Material font, as the KMP kit's are in
  Compose's `FontFamily.SansSerif`, even when a `textTheme` with another
  font is given. They had no font of their own: most of the kit's text
  took a given `textTheme`'s font, while its button labels took the
  engine's default. The dialog, navigation bar and tooltip text that
  `M3ETheme` sets now keeps the platform's font and colours; it had lost
  them.
- **The KMP kit's text fields:** `M3EInputField` and `M3EAmountField`
  draw their label 6dp above the field, as the KMP fields, where
  `M3EInputDecoration`'s label floats in it; the supporting text sits 4dp
  under it. The app owns the text (`value`, `onChanged`), as with
  `M3ESearchBar`. In error the border, cursor, label, supporting text and
  trailing icon turn `error`, and assistive tech hears "Invalid input".
  Disabled, a field in error is drawn disabled with no error border, as
  Compose's `OutlinedTextField`. The example's quick entry sheet uses
  them, as the KMP sample does.
- **The amount's currency symbol** is centred on the input line, as
  Compose centres a text field's prefix; it sat 3dp lower, on the input's
  baseline.
- **The type scale centres its glyphs in the line height**
  (`TextLeadingDistribution.even`), as the KMP kit's styles keep Compose's
  `LineHeightStyle(Center, Trim.None)` and as Flutter's own Material 3
  styles do. Where text inherits nothing, such as a button's label, it
  sat up to 1dp lower than in Compose.
- **Large text sizes, as Compose:** the buttons of the empty and error
  state cards and the snack bar's action keep Compose's padding (24 by
  8dp; 12 by 8dp for the action) at any text size, where Flutter's buttons
  narrow theirs and drop the top and bottom padding, so they no longer
  look squeezed at large text sizes. The inline error card and the snack
  bar give their button at most the room the rest of the row leaves, as a
  Compose `Row`, so a long label wraps instead of overflowing. A text
  field grows with its text, 16dp above and below, once its line is taller
  than 24dp, where it kept 4dp more below.
- **`M3EPageSkeleton` in a short space, as KMP's column:** each part, and
  each gap, gets at most the height left, so the last parts shrink, to
  nothing if need be, where they ran past the bottom edge and were cut
  off.
- **`M3EExpandablePillTile` opens and closes to the last pixel**, as
  Compose's `expandVertically`, which springs the clip in pixels: its
  spring ended within 1% of the options' height and jumped the rest, 0.7dp
  for one row of pills.
- **A multi-line `M3EInputField` as Compose's:** 16dp above and below its
  text however many lines it takes, and 56dp while it takes one, the
  padding following the text as it is typed. Once its text took two lines
  it was 4dp taller than Compose's, its text 2dp lower.
- **Disabled pills and add button in Material's colours:** a disabled
  `M3ESelectablePillChip` keeps its fill, as Compose's `SegmentedButton`,
  so it still shows which pill is selected, with its label and icon in
  onSurface at 38% and its outline at 12%; a disabled `M3EAddFab` is
  Material's disabled FAB, an onSurface 12% container with an onSurface
  38% icon. Both were drawn at half opacity, unlike the kit's other
  disabled components.
- **Disabled forms, as the KMP kit's `enabled = false`:** `M3ESettingRow`
  with a null `onTap` and `M3EToggleRow` with a null `onChanged` are
  disabled, as Material's `SwitchListTile`. They take no tap or focus, play
  no haptic, and say they are disabled. Their texts, chevron and badge are
  in Compose's disabled list item colour (onSurface at 38%), and the switch
  is in Compose's disabled colours. `M3ETheme` gives every disabled
  `Switch` those colours, which are opaque (its tokens over `surface`), so
  a disabled switch on a tinted card is as grey as Compose's; Flutter's
  translucent ones took the card's tint. `M3ESearchBar` has `enabled`.
  `M3EInputDecoration` dims its hint, helper text, currency symbol and
  icons in a disabled `TextField`, and keeps its container with no border.
- **Performance:** what animates on every frame repaints only itself, as
  Compose's draw phase would: `M3EShellNavBar` under a drag (on its own
  layer, its pill laid out without laying out the bar), the confirm
  button's spinner, the skeleton's pulse. Tests count the page's paints.
- **Tokens:** the kit's values (brand seed, radii, motion, easing, haptics)
  come from `tokens/m3e-tokens.json`, shared with the KMP kit, through a
  generated `M3ETokens` that the package does not export.
- **Docs:** every public member has a dartdoc (`flutter analyze` enforces
  it with `public_member_api_docs` and `comment_references`). The guide in
  the repository's `docs/` covers theming and every component, with
  examples that `test/docs/` compiles and renders.
- **Fixed while documenting:** `M3EDashedVerticalLine` is 0 high in an
  unbounded height (it froze painting an endless line) and repaints for a
  new `strokeWidth`. `M3EWaveFillClipper` takes a `textDirection` and grows
  from the right in right-to-left. `M3EAddFab` blends its colours in Oklab.
  `M3EFormCard` puts `trailing` at the end without a title.
  `M3EExpandablePillTile.enableHaptics` silences its options too, through a
  new `enableHaptics` on `M3ESelectablePillGroup` and `M3ESelectablePillChip`.
  `M3EShellNavBarStyle.dragScale` is the scale applied, now 1.02 (it was
  1.03, applied less 0.01: the same look). The empty and error states'
  buttons play a light haptic, as the kit's other buttons do.
- **Fixed in review:** `M3ECapsuleBarChart`'s bars are as high as a share
  of the largest finite value, so its bar reaches the top however small the
  values (under 0.01 none did), and a NaN value draws no bar of its own
  without taking the others with it (it drew none).
- **Fixed in review:** `M3ECapsuleBarChart`'s labels are drawn whole on one
  line; when they do not all fit (31 days, or 12 months on a phone), only
  every few is drawn, and always the selected bar's. They wrapped and were
  cut off.
- **Fixed in review:** screen readers read `M3EStatBentoCard`'s label, its
  value, then its trend, as the KMP kit's; they read the trend first.
- **Fixed in review:** `M3EInputDecoration.amount`'s hint is by default a
  zero with two decimals as the app's locale writes numbers ("0,00" in
  German), no longer always "0.00"; `M3EInputDecoration.defaultAmountHint`
  gives it to an app's own fields. The package now depends on `intl` for it.
- **Fixed in review:** `M3EStepSliderCard` tells stops apart by their
  numbers, as the KMP card: its last stop is `max` (Flutter's slider can
  round it past `max`, which failed the slider's assertion), the stop the
  thumb is at, a rounding away, plays no haptic and reaches no callback,
  and halfway between two stops it shows the lower. Its readout stays in
  the range on a continuous slider too, and a value that is not a number
  shows at `min`.
