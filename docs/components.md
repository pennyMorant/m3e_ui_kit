# Components

Every component of the three kits, with an example in each kit that has
it. Set up the theme first ([Theming](theming.md)): the components read
their colours, type and haptics from it.

The Compose and Flutter examples use Material's rounded icons. In Compose
they come from `androidx.compose.material:material-icons-extended`, which
the kit uses inside but does not pass on: declare it yourself to use them.
The SwiftUI examples use SF Symbols. The Flutter examples that keep state
show the body of a `State` class, and the SwiftUI ones the members of a
`View`.

- [Kits compared](#kits-compared)
- [Buttons and choices](#buttons-and-choices)
- [Lists and forms](#lists-and-forms)
- [Navigation](#navigation)
- [Dialogs, sheets and messages](#dialogs-sheets-and-messages)
- [Empty, error and loading states](#empty-error-and-loading-states)
- [Figures and charts](#figures-and-charts)
- [Badges and shapes](#badges-and-shapes)

## Kits compared

The Flutter and KMP kits look and behave the same where both have a
component, under the same name. Where the two frameworks differ in idiom,
each kit follows its own: Compose's `onClick` is Flutter's `onPressed` or
`onTap`, a dialog is a composable in Compose and a `show…` function in
Flutter, and Compose's text fields are components where Flutter's are a
decoration for `TextField`.
Where Compose has a Material component that Flutter lacks, the Flutter kit
has a port of it, from Compose's source, and the KMP kit uses Compose's
own: the toggle buttons, button groups and split button, the floating
toolbar, Material's top app bars and their action rows, the wide
navigation rail and short navigation bar, the drag handle, the wavy
progress indicators, and `M3EFabMenu` and `M3EToggleFab` under the FAB
menu. The ports take Compose's names with the kit's `M3E`
prefix, and the KMP examples below use Compose's components themselves.

The SwiftUI kit (iOS 26 and later) has the same components under the same
names, with the same parts, states and moments, drawn in iOS's own style:
system controls, Liquid Glass and SF Symbols. Where iOS has its own answer,
the component is that: the bottom navigation is the system tab bar, the
confirm dialog an alert. Its parameters follow SwiftUI's idiom: a `Binding`
for what a component changes, an `action` for what it does, and a modifier,
as SwiftUI's alerts, sheets and navigation bars are, for the confirm
dialog, the bottom sheet, the snack bar and the app bars. It has none of
the Material ports, nor Material's shapes.

In the Compose and Flutter kits every tappable component is reached with
Tab and activated with Enter, and shows Compose's ripple state layer in
its content colour while a mouse hovers it (8%) or it has keyboard focus
(10%), as Material's own components do. The pressable card, whose press is
a scale and not a ripple, shows them too.

Each kit disables a component in its own idiom:

- Compose: pass `enabled = false`.
- Flutter: pass a null callback, as Flutter's buttons and switches do, or
  `enabled: false` where Flutter's own widget has that parameter (the text
  fields, the search bar).
- SwiftUI: apply `disabled(_:)`.

A disabled component takes no input, plays no haptic and shows no hover
layer, and assistive tech reports it as disabled.

At large text sizes the Compose and Flutter kits grow alike: their buttons
keep Compose's padding (24 by 8dp, 12 by 8dp for a text button), and a
text field grows with its text, 16dp above and below it, once its line is
taller than 24dp. Flutter's own Material buttons narrow their side padding
and drop the top and bottom padding as the text grows, and `M3ETheme`
leaves them so, as a theme can't tell a button with an icon, padded 16dp
at its start, from one without. For a button of your own that grows as
Compose's, pass `padding: EdgeInsets.symmetric(horizontal: 24, vertical:
8)` in its style.

| Component | Compose (KMP) | Flutter | SwiftUI | NSH |
|---|---|---|---|---|
| Confirm button | `M3EConfirmButton` | `M3EConfirmButton` | `M3EConfirmButton` | `M3EConfirmButton` |
| Pill segmented control | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` |
| Selectable pills | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` |
| Expandable choice tile | `M3EExpandablePillTile` | `M3EExpandablePillTile` | `M3EExpandablePillTile` | `M3EExpandablePillTile` |
| Step slider card | `M3EStepSliderCard` | `M3EStepSliderCard` | `M3EStepSliderCard` | `M3EStepSliderCard` |
| Range slider | Compose's `RangeSlider` | Flutter's `RangeSlider` | `M3ERangeSlider` | `M3ERangeSlider` |
| Slider, centred or vertical | Compose's `CenteredTrack`, `VerticalSlider` | `M3ESlider` | — (iOS's `Slider`) | `M3ESlider` |
| Chips | Compose's `AssistChip`, `FilterChip`, `InputChip`, `SuggestionChip` | Flutter's `ActionChip`, `FilterChip`, `InputChip`, `ChoiceChip` | — | `M3EChip` |
| Cards | Compose's `Card`, `ElevatedCard`, `OutlinedCard` | Flutter's `Card`, `Card.outlined`, `Card.filled` | — | `M3ECard` |
| Carousel | Compose's `HorizontalMultiBrowseCarousel`, `HorizontalCenteredHeroCarousel`, `HorizontalUncontainedCarousel` | `M3ECarousel` | `M3ECarousel` | `M3ECarousel` |
| Date and time pickers | Compose's `DatePickerDialog`, `DateRangePicker`, `TimePickerDialog` | Flutter's `showDatePicker`, `showDateRangePicker`, `showTimePicker` | — (iOS's `DatePicker`) | `M3EDatePickerDialog`, `M3EDateRangePickerDialog`, `M3ETimePickerDialog` |
| Floating action button | Compose's `FloatingActionButton`, its sizes and extended forms | Flutter's `FloatingActionButton` | — | `M3EFab` |
| Add button | `M3EAddFab` | `M3EAddFab` | `M3EAddFab` | `M3EAddFab` |
| Toggle buttons | Compose's `ToggleButton` (+ `ElevatedToggleButton`, `FilledTonalToggleButton`, `OutlinedToggleButton`) | `M3EToggleButton` (+ `M3EElevatedToggleButton`, `M3EFilledTonalToggleButton`, `M3EOutlinedToggleButton`) | — | `M3EToggleButton` |
| Button groups | Compose's `ButtonGroup` | `M3EButtonGroup` | — | `M3EButtonGroup` |
| Split button | Compose's `SplitButtonLayout` | `M3ESplitButtonLayout` | — | `M3ESplitButton` |
| Menu | Compose's `DropdownMenuPopup`, `DropdownMenuGroup` | `M3EDropdownMenu`, `M3EDropdownMenuGroup` | — (iOS's `Menu`) | `M3EDropdownMenu` |
| Radio button | Compose's `RadioButton` | `M3ERadioButton` | — (a `Picker`) | `M3ERadioGroup` |
| List items | Compose's `ListItem`, `SegmentedListItem` | `M3EListItem`, `M3ESegmentedListItem` | — (iOS's `List`) | `M3EListItem`, `M3ESegmentedList` |
| Swipe to dismiss | Compose's `SwipeToDismissBox` | `M3ESwipeToDismissBox` | — (iOS's `swipeActions`) | `M3ESwipeToDismissBox` |
| Segmented card list | `M3ESegmentedCardList` | `M3ESegmentedCardList` | `M3ESegmentedCardList` | `M3ESegmentedCardList` |
| Setting and switch rows | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` |
| Text fields | `M3EInputField`, `M3EAmountField` | `M3EInputField`, `M3EAmountField` (or `M3EInputDecoration` on a `TextField`) | `M3EInputField`, `M3EAmountField` | `M3EInputField`, `M3EAmountField` |
| Form card | `M3EFormCard` | `M3EFormCard` | `M3EFormCard` | `M3EFormCard` |
| Search bar | `M3ESearchBar` | `M3ESearchBar` | `M3ESearchBar` | `M3ESearchBar` |
| Search that opens | `M3ESearchView` | `M3ESearchView` | — (iOS's `searchable`) | `M3ESearchView` |
| Bottom navigation | `M3ENavBar` | `M3ENavBar` | `M3ENavBar` (the system tab bar) | `M3ENavBar` |
| The kit's floating bar | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) | `M3EShellNavBar` (the system tab bar) | `M3EShellNavBar` |
| Material's short bar | Compose's `ShortNavigationBar` | `M3EShortNavigationBar` (a port) | — | `M3EShortNavigationBar` |
| Navigation for any window | `M3ENavigationSuiteScaffold` | `M3ENavigationSuiteScaffold` | `M3ENavigationSuiteScaffold` (a tab bar that becomes a sidebar on iPad) | `M3ENavigationSuiteScaffold` |
| Wide navigation rail | Compose's `WideNavigationRail`, `ModalWideNavigationRail` | `M3EWideNavigationRail`, `M3EModalWideNavigationRail` | — | `M3EWideNavigationRail`, `M3EModalWideNavigationRail` |
| Floating toolbar | Compose's `HorizontalFloatingToolbar`, `VerticalFloatingToolbar` | `M3EHorizontalFloatingToolbar`, `M3EVerticalFloatingToolbar` | — | `M3EFloatingToolbar` |
| Drag handle | Compose's `VerticalDragHandle` | `M3EVerticalDragHandle` | — | `M3EVerticalDragHandle` |
| Tabs | Compose's `PrimaryTabRow`, `SecondaryTabRow` and scrollable forms | `M3ETabRow` | — (a segmented `Picker`) | `M3ETabRow` |
| Tab stack | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` |
| FAB menu | `M3EExpandableFab` | `M3EExpandableFab` (on `M3EFabMenu`, `M3EToggleFab`) | `M3EExpandableFab` (its actions in a menu) | `M3EExpandableFab` |
| App bars | `M3EShellAppBar`, `M3ESecondaryAppBar` | `M3EShellAppBar`, `M3ESecondaryAppBar` | `m3eShellAppBar`, `m3eSecondaryAppBar` (the navigation bar) | `M3EShellAppBar`, `M3ESecondaryAppBar` |
| Material's app bars | Compose's `TopAppBar`, `MediumFlexibleTopAppBar`, `LargeFlexibleTopAppBar` | `M3ETopAppBar`, `M3EMediumFlexibleTopAppBar`, `M3ELargeFlexibleTopAppBar` | — | `M3ETopAppBar`, `M3EFlexibleAppBarPage` |
| App bar actions | Compose's `AppBarRow`, `AppBarColumn` | `M3EAppBarRow`, `M3EAppBarColumn` | — | `M3EAppBarActions` |
| Confirm dialog | `M3EConfirmDialog` | `showM3EConfirmDialog` | `m3eConfirmDialog` (an alert) | `M3EConfirmDialog` |
| Bottom sheet | `M3EBottomSheet` | `showM3EBottomSheet` | `m3eBottomSheet` | `M3EBottomSheet` |
| Bottom sheet that stays | Compose's `BottomSheetScaffold` | `M3EBottomSheetScaffold` | — (a `sheet` with `presentationDetents`) | `M3EBottomSheetScaffold` |
| Option sheet | `M3EOptionSheet` | `showM3EOptionSheet` | `m3eOptionSheet` | `M3EOptionSheet` |
| Floating snack bar | `M3EFloatingSnackBar` | `M3EFloatingSnackBar` | `m3eFloatingSnackBar` | `M3EFloatingSnackBar` |
| Snack bar host | `M3ESnackBarHost`, `showM3ESnackBar` | `M3ESnackBarHost`, `showM3ESnackBar` | `m3eFloatingSnackBar` (it times itself) | `M3ESnackBarHost`, `showM3ESnackBar` |
| Rich tooltip | Compose's `TooltipBox`, `RichTooltip` | `M3ERichTooltip` | — (a `popover`) | `M3ERichTooltip` |
| Empty state | `M3EEmptyStateCard` | `M3EEmptyStateCard` | `M3EEmptyStateCard` | `M3EEmptyStateCard` |
| Error state | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` |
| Page skeleton | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` |
| App loading screen | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` |
| Pull to refresh | Compose's `PullToRefreshBox` | `M3EPullToRefreshBox` | — (iOS's `refreshable`) | — (NSH's `Scroll` with `onRefresh`) |
| Staggered entrance | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` |
| Currency text | `M3ECurrencyText` | `M3ECurrencyText` | `M3ECurrencyText` | `M3ECurrencyText` |
| Linear progress | `M3EGappedLinearProgress` | `M3EGappedLinearProgress` | `M3EGappedLinearProgress` | `M3ELinearProgress` |
| Ring progress | `M3EAnimatedRingProgress` | `M3EAnimatedRingProgress` | `M3EAnimatedRingProgress` | `M3ERingProgress` |
| Wavy progress | Compose's `LinearWavyProgressIndicator`, `CircularWavyProgressIndicator` | `M3ELinearWavyProgressIndicator`, `M3ECircularWavyProgressIndicator` | — | `M3ELinearWavyProgress`, `M3ECircularWavyProgress` |
| Stat card | `M3EStatBentoCard` | `M3EStatBentoCard` | `M3EStatBentoCard` | `M3EStatBentoCard` |
| Bar chart | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` |
| Pressable card | `M3EPressableCard` | `M3EPressableCard` | `M3EPressableCard` | `M3EPressableCard` |
| Badges | `M3EIconBadge`, `M3EScallopedBadge` | `M3EIconBadge`, `M3EScallopedBadge` | `M3EIconBadge` | `M3EIconBadge`, `M3EExpressiveBadge` |
| Decorative shapes | `M3EExpressiveShapes`, `M3EExpressiveBadge` and others | `M3EExpressiveShapes`, `M3EExpressiveBadge` and others | `M3EDashedVerticalLine` only | `M3EShape`, `M3EExpressiveBadge`, `M3EDashedVerticalLine` |

The NSH kit's components are in [its README](../nsh/README.md), with their
examples in its [example app](../nsh/example/App.tsx); the sections below show
the other three kits.

Each component's own documentation (KDoc in the KMP kit, dartdoc in the
Flutter kit, doc comments in the SwiftUI kit) describes every parameter.

## Buttons and choices

### Confirm button

A full-width 52dp pill for a screen's main action, with a light haptic when
pressed. While pressed its corners squeeze in to 12dp, as Compose's
Expressive buttons do (`ButtonDefaults.shapesFor` its height), and round
out again on release. While loading it shows a spinner instead of its label and takes no
presses, but keeps its colours, and assistive tech still hears its label.

<!-- snippet: kmp/confirm_button -->
```kotlin
var saving by remember { mutableStateOf(false) }
M3EConfirmButton(
    label = "Save",
    onClick = { saving = true }, // start the work; set saving back to false when it ends
    loading = saving,
)
```

<!-- snippet: flutter/confirm_button -->
```dart
bool saving = false;

@override
Widget build(BuildContext context) {
  return M3EConfirmButton(
    label: 'Save',
    state: saving
        ? M3EConfirmButtonState.loading
        : M3EConfirmButtonState.idle,
    // Start the work here; set saving back to false when it ends.
    onPressed: () => setState(() => saving = true),
  );
}
```

In SwiftUI it is iOS's prominent capsule in the tint, in Liquid Glass, at
iOS's large control size, which is about as high as the other kits' 52
points at the standard text size; its title grows with Dynamic Type.
Disable it with `.disabled(_:)`, as any button.

<!-- snippet: swift/confirm_button -->
```swift
@State private var isSaving = false

var body: some View {
    M3EConfirmButton("Save", isLoading: isSaving) {
        isSaving = true // start the work; set it back to false when it ends
    }
}
```

The Flutter button also has a leading `icon`, a `loadingLabel` beside the
spinner and a success state (`M3EConfirmButtonState.success`, with a
`successLabel` and a drawn checkmark).

### Pill segmented control

Connected pill segments for one choice among a few. The selected segment
turns into a full pill; its corners morph on the theme's fast spatial
spring and its colours change on the default effects spring (at once under
reduced motion). Each segment is drawn 40dp high inside a 48dp touch
target. `scrollable` and `equalWidth` fit more or longer labels.

<!-- snippet: kmp/pill_segmented_control -->
```kotlin
var period by remember { mutableStateOf("Month") }
M3EPillSegmentedControl(
    value = period,
    items = listOf(
        M3EPillSegmentItem(value = "Week", label = "Week"),
        M3EPillSegmentItem(value = "Month", label = "Month"),
        M3EPillSegmentItem(value = "Year", label = "Year"),
    ),
    onValueChange = { period = it },
)
```

<!-- snippet: flutter/pill_segmented_control -->
```dart
String period = 'Month';

@override
Widget build(BuildContext context) {
  return M3EPillSegmentedControl<String>(
    value: period,
    items: const [
      M3EPillSegmentItem(value: 'Week', label: 'Week'),
      M3EPillSegmentItem(value: 'Month', label: 'Month'),
      M3EPillSegmentItem(value: 'Year', label: 'Year'),
    ],
    onChanged: (value) => setState(() => period = value),
  );
}
```

In SwiftUI the selected segment is one capsule in the tint that slides to
the segment tapped, over a capsule track, where the other kits draw each
segment as its own pill; to VoiceOver the control is a tab bar. A title is
never cut short: segments that do not fit side by side scroll sideways.
The other titles are in iOS's label colour, as in iOS's segmented control,
and each segment takes taps across the track's whole height, at least 44
points, iOS's smallest tap target.

<!-- snippet: swift/pill_segmented_control -->
```swift
@State private var period = "Month"

var body: some View {
    M3EPillSegmentedControl(selection: $period, items: [
        M3EPillSegmentItem("Week", value: "Week"),
        M3EPillSegmentItem("Month", value: "Month"),
        M3EPillSegmentItem("Year", value: "Year"),
    ])
}
```

### Selectable pills

A wrapping row of pills for one choice among many, 8dp apart both ways.
Choosing a pill plays a selection haptic; `enableHaptics` set to false
turns it off for one group.

<!-- snippet: kmp/selectable_pill_group -->
```kotlin
val categories = listOf("Food", "Transport", "Rent", "Fun")
var category by remember { mutableStateOf(categories.first()) }
M3ESelectablePillGroup(
    items = categories,
    selected = category,
    labelOf = { it },
    onSelect = { category = it },
)
```

<!-- snippet: flutter/selectable_pill_group -->
```dart
static const categories = ['Food', 'Transport', 'Rent', 'Fun'];
String category = categories.first;

@override
Widget build(BuildContext context) {
  return M3ESelectablePillGroup<String>(
    items: categories,
    selectedValue: category,
    valueBuilder: (item) => item,
    labelBuilder: (context, item) => item,
    onSelected: (item) => setState(() => category = item),
  );
}
```

<!-- snippet: swift/selectable_pill_group -->
```swift
private let categories = ["Food", "Transport", "Rent", "Fun"]
@State private var category = "Food"

var body: some View {
    M3ESelectablePillGroup(categories, selection: $category) { Text($0) }
}
```

The groups also take an icon per item (Compose `iconOf`, Flutter
`iconBuilder`, SwiftUI `systemImage`), a callback for tapping the selected
pill again (`onReselect`, `onReselected`, `onReselect`) and an outlined
style for unselected pills
(`M3ESelectablePillStyle.FilledSelectedOutlineRest`;
`.filledSelectedOutlineRest` in Flutter and SwiftUI).

`M3ESelectablePillChip` is one pill on its own, for a layout of your own.
Tapping an unselected pill plays a selection haptic and selects it; tapping
the selected one calls the reselect callback instead, without a haptic. In
Compose it is a radio button, so put the pills in a
`Modifier.selectableGroup()`. In SwiftUI a selected pill is tinted, as iOS's
tinted buttons are, an unselected one's title is in iOS's label colour, and
to VoiceOver it is a button that says whether it is selected, as iOS has no
radio button.

A disabled pill (Compose `enabled = false`, Flutter a null `onSelected`)
keeps its fill, as Compose's `SegmentedButton` does, so it still shows
which pill is selected; its label and icon are in Material's disabled
colour (onSurface at 38%) and its outline, if any, at 12%. In SwiftUI a
disabled pill is drawn at half opacity.

<!-- snippet: kmp/selectable_pill_chip -->
```kotlin
val periods = listOf("Week", "Month", "Year")
var period by remember { mutableStateOf("Month") }
Row(Modifier.selectableGroup(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
    for (option in periods) {
        M3ESelectablePillChip(
            selected = period == option,
            onSelect = { period = option },
            label = option,
            style = M3ESelectablePillStyle.FilledSelectedOutlineRest,
        )
    }
}
```

<!-- snippet: swift/selectable_pill_chip -->
```swift
private let periods = ["Week", "Month", "Year"]
@State private var period = "Month"

var body: some View {
    HStack(spacing: 8) {
        ForEach(periods, id: \.self) { option in
            M3ESelectablePillChip(
                option,
                isSelected: period == option,
                style: .filledSelectedOutlineRest
            ) {
                period = option
            }
        }
    }
}
```

### Expandable choice tile

A settings tile that shows its current choice as a badge and opens the
choices inline, as selectable pills, instead of in a sheet. Tapping the
tile or a choice plays a selection haptic; picking a choice, or tapping the
current one, closes it. It opens at once under reduced motion. In Compose
the tile is Material's `ListItem`, and screen readers get expand and
collapse actions on it.

<!-- snippet: kmp/expandable_pill_tile -->
```kotlin
var currency by rememberSaveable { mutableStateOf("USD") }
M3EExpandablePillTile(
    icon = Icons.Rounded.Payments,
    title = "Currency",
    items = listOf("USD", "EUR", "JPY"),
    selected = currency,
    labelOf = { it },
    selectedBadgeLabel = currency,
    onSelect = { currency = it },
)
```

<!-- snippet: flutter/expandable_pill_tile -->
```dart
String currency = 'USD';

@override
Widget build(BuildContext context) {
  return M3EExpandablePillTile<String>(
    icon: Icons.payments_rounded,
    title: 'Currency',
    items: const ['USD', 'EUR', 'JPY'],
    selectedValue: currency,
    valueBuilder: (item) => item,
    labelBuilder: (context, item) => item,
    selectedBadgeLabel: currency,
    onChanged: (item) => setState(() => currency = item),
  );
}
```

In SwiftUI it is a grouped row, as in Settings, with an `M3EIconBadge`; its
chevron turns down as it opens, as `DisclosureGroup`'s does, and VoiceOver
reads it as one. It has no background of its own: put it in a card or a
grouped section.

<!-- snippet: swift/expandable_pill_tile -->
```swift
@State private var currency = "USD"

var body: some View {
    M3EExpandablePillTile(
        "Currency",
        systemImage: "dollarsign.circle.fill",
        items: ["USD", "EUR", "JPY"],
        selection: $currency,
        selectedBadgeLabel: Text(currency)
    ) { Text($0) }
}
```

### Step slider card

A card with a title, Material's slider and its value, which counts to a new
value through the stops between. Each kit counts the stops as its own
`Slider` does: Compose's `steps` is the number of stops between the two
ends, Flutter's `divisions` the number of intervals (one more than
`steps`). The slider and the readout show the value within the range and,
on a stepped slider, at the nearest stop (the lower, halfway between two,
as Compose's slider places its thumb); a stepped slider's callback gets
only stops. Reaching another stop plays a haptic tick; a continuous slider
(`steps = 0`, or no `divisions`) plays none, as Material's slider. Stops
are told apart by their numbers, so a value a rounding away from the stop
shown (Compose's slider can report 30.000002 for 30) is that stop. To
screen readers the slider is named by the title and says the readout, so
neither is read twice.

<!-- snippet: kmp/step_slider_card -->
```kotlin
var budget by remember { mutableFloatStateOf(500f) }
M3EStepSliderCard(
    title = "Monthly budget",
    value = budget,
    onValueChange = { budget = it },
    valueRange = 0f..1000f,
    steps = 9, // 9 stops between the ends: 0, 100, 200 … 1000
    valueFormatter = { "$" + it.toInt() },
)
```

<!-- snippet: flutter/step_slider_card -->
```dart
double budget = 500;

@override
Widget build(BuildContext context) {
  return M3EStepSliderCard(
    title: 'Monthly budget',
    value: budget,
    onChanged: (value) => setState(() => budget = value),
    max: 1000,
    divisions: 10, // stops at 0, 100, 200 … 1000
    valueFormatter: (value) => '\$${value.round()}',
  );
}
```

SwiftUI's `step` is the distance between two stops, as SwiftUI's `Slider`
takes it (no `step`: a continuous slider), and the value's digits roll to a
new value instead of counting through the stops between.

<!-- snippet: swift/step_slider_card -->
```swift
@State private var budget = 500.0

var body: some View {
    M3EStepSliderCard(
        "Monthly budget",
        value: $budget,
        in: 0...1000,
        step: 100 // stops at 0, 100, 200 … 1000
    ) { "$\(Int($0))" }
}
```

### Slider

A plain slider is Material's own in both kits: Compose's `Slider`, and
Flutter's in the kit's theme. Two more forms are here. A centred slider's
bar grows from the middle to either side, for a value that goes both ways
from a neutral one, such as a balance. A vertical one runs down, or up from
the bottom, as a volume does.

In Compose they are Material's own. The Flutter kit has a port, `M3ESlider`
with `centered`, and `M3ESlider.vertical`. Its `trackSize` can be any of
Material's five, 16, 24, 40, 56 and 96, and the handle follows.

<!-- snippet: kmp/slider -->
```kotlin
val balance = remember { SliderState(value = 0f, trackRange = -1f..1f) }
val volume = remember { SliderState(value = 0.4f) }
Column {
    // The bar grows from the middle to either side.
    Slider(
        state = balance,
        onValueChange = { balance.value = it },
        track = { SliderDefaults.CenteredTrack(it) },
    )
    VerticalSlider(
        state = volume,
        onValueChange = { volume.value = it },
        modifier = Modifier.height(200.dp),
        topToBottom = false, // louder is up
    )
}
```

<!-- snippet: flutter/slider -->
```dart
double balance = 0;
double volume = 0.4;

@override
Widget build(BuildContext context) {
  return Column(
    children: [
      // The bar grows from the middle to either side.
      M3ESlider(
        value: balance,
        min: -1,
        centered: true,
        onChanged: (value) => setState(() => balance = value),
      ),
      SizedBox(
        height: 200,
        child: M3ESlider.vertical(
          value: volume,
          topToBottom: false, // louder is up
          onChanged: (value) => setState(() => volume = value),
        ),
      ),
    ],
  );
}
```

In SwiftUI use iOS's `Slider`, which can start its bar at a `neutralValue`.

### Range slider

A slider with two handles, for a range such as a price. In Compose and
Flutter it is Material's own `RangeSlider`. iOS has none, so the SwiftUI kit
draws one as iOS's slider: a thin track in the tint between two white
capsules. The handles stop at each other, and with a `step` on its stops.
VoiceOver finds each by itself.

<!-- snippet: swift/range_slider -->
```swift
@State private var price = 100.0...350.0

var body: some View {
    M3ERangeSlider("Price", range: $price, in: 0...500, step: 10) { "$\(Int($0))" }
}
```

### Add button

A large round `+` FAB without a shadow that plays a light haptic when
pressed. With `expanded` it turns `primary` and its `+` turns into an `×`,
with an overshooting pop (at once under reduced motion). `tooltip` names it
for screen readers and shows on a long press. In Compose it takes
`enabled`, which Material's `FloatingActionButton` lacks; in Flutter a null
`onPressed` disables it. Disabled, it is Material's disabled FAB (Material
Components' M3 FAB): an onSurface 12% container with an onSurface 38%
icon, as a disabled button's.

<!-- snippet: kmp/add_fab -->
```kotlin
Scaffold(
    floatingActionButton = { M3EAddFab(onClick = addEntry, tooltip = "Add entry") },
) { padding ->
    Text("Entries", Modifier.padding(padding))
}
```

<!-- snippet: flutter/add_fab -->
```dart
return Scaffold(
  floatingActionButton: M3EAddFab(onPressed: addEntry, tooltip: 'Add entry'),
  body: const Center(child: Text('Entries')),
);
```

In SwiftUI it is a round Liquid Glass button in the tint, 64 points
across, put over the content with an `overlay`; `isExpanded` turns its `+`
into an `×`. Its title names it for VoiceOver, and the large content viewer
shows the title on a long press at accessibility text sizes; disable it
with `.disabled(true)`.

<!-- snippet: swift/add_fab -->
```swift
Text("Entries")
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(alignment: .bottomTrailing) {
        M3EAddFab("Add entry", action: addEntry)
            .padding()
    }
```

### Toggle buttons

A button that stays on or off. Off, it is a fully round pill; on, a
`primary` rounded square; while pressed its corners squeeze in, all on the
theme's springs (at once under reduced motion). The elevated, tonal and
outlined toggle buttons take the same arguments. Of Compose's five sizes,
Flutter's `size` picks one and sets the padding, icon size and type to
match; Compose sets them with `ButtonDefaults`' `…For(height)` functions.
Screen readers hear a checkbox, or a radio button in a group where one is
picked.

<!-- snippet: kmp/toggle_button -->
```kotlin
var starred by remember { mutableStateOf(false) }
// Round when off, a primary rounded square when on; the corners squeeze
// while pressed. ElevatedToggleButton, FilledTonalToggleButton and
// OutlinedToggleButton take the same arguments.
ToggleButton(
    checked = starred,
    onCheckedChange = { starred = it },
    icon = {
        Icon(
            if (starred) Icons.Rounded.Star else Icons.Rounded.StarBorder,
            contentDescription = null,
        )
    },
) {
    Text("Starred")
}
```

<!-- snippet: flutter/toggle_button -->
```dart
bool starred = false;

@override
Widget build(BuildContext context) {
  // Round when off, a primary rounded square when on; the corners
  // squeeze while pressed. Elevated, FilledTonal and Outlined variants
  // take the same arguments.
  return M3EToggleButton(
    value: starred,
    onChanged: (value) => setState(() => starred = value),
    icon: Icon(starred ? Icons.star_rounded : Icons.star_border_rounded),
    child: const Text('Starred'),
  );
}
```

### Button groups

A row of buttons 12 apart. The one pressed grows by 15% and its neighbours
give way, on the theme's fast spatial spring. Items can share the width by weight,
and those that do not fit go into a menu behind a "More options" button
(in Compose, pass `ButtonGroupDefaults.OverflowIndicator` as the group's
`overflowIndicator`; Flutter shows it by default). Compose builds the
items in a scope (`clickableItem`, `toggleableItem`); Flutter takes a list
(`M3EButtonGroupItem.clickable`, `.toggleable`, `.custom`).

<!-- snippet: kmp/button_group -->
```kotlin
// The pressed button grows and its neighbours give way. Buttons that do
// not fit go into a menu behind a "more" button.
ButtonGroup(
    overflowIndicator = { menuState -> ButtonGroupDefaults.OverflowIndicator(menuState) },
) {
    clickableItem(
        onClick = copy,
        label = "Copy",
        icon = { Icon(Icons.Rounded.ContentCopy, contentDescription = null) },
    )
    clickableItem(
        onClick = paste,
        label = "Paste",
        icon = { Icon(Icons.Rounded.ContentPaste, contentDescription = null) },
    )
    clickableItem(onClick = share, label = "Share")
}
```

<!-- snippet: flutter/button_group -->
```dart
Widget editActions({
  required VoidCallback copy,
  required VoidCallback paste,
  required VoidCallback share,
}) {
  // The pressed button grows and its neighbours give way. Buttons that do
  // not fit go into a menu behind a "more" button.
  return M3EButtonGroup(
    items: [
      M3EButtonGroupItem.clickable(
        onPressed: copy,
        label: 'Copy',
        icon: const Icon(Icons.copy_rounded),
      ),
      M3EButtonGroupItem.clickable(
        onPressed: paste,
        label: 'Paste',
        icon: const Icon(Icons.content_paste_rounded),
      ),
      M3EButtonGroupItem.clickable(onPressed: share, label: 'Share'),
    ],
  );
}
```

A connected group is a single choice: toggle buttons 2 apart, round only at
the group's two ends, the selected one fully round. The shapes come from
the button group defaults.

<!-- snippet: kmp/connected_button_group -->
```kotlin
val ranges = listOf("Day", "Week", "Month")
var selected by remember { mutableIntStateOf(0) }
// Toggle buttons 2 apart, round only at the group's ends; the selected
// one turns fully round.
Row(horizontalArrangement = Arrangement.spacedBy(ButtonGroupDefaults.ConnectedSpaceBetween)) {
    ranges.forEachIndexed { index, range ->
        ToggleButton(
            checked = selected == index,
            onCheckedChange = { selected = index },
            modifier = Modifier
                .weight(1f)
                .semantics { role = Role.RadioButton }, // radio buttons to TalkBack
            shapes = when (index) {
                0 -> ButtonGroupDefaults.connectedLeadingButtonShapes()
                ranges.lastIndex -> ButtonGroupDefaults.connectedTrailingButtonShapes()
                else -> ButtonGroupDefaults.connectedMiddleButtonShapes()
            },
        ) {
            Text(range)
        }
    }
}
```

<!-- snippet: flutter/connected_button_group -->
```dart
static const ranges = ['Day', 'Week', 'Month'];
int selected = 0;

@override
Widget build(BuildContext context) {
  // Toggle buttons 2 apart, round only at the group's ends; the selected
  // one turns fully round.
  return Row(
    spacing: M3EButtonGroupDefaults.connectedSpaceBetween,
    children: [
      for (var i = 0; i < ranges.length; i++)
        Expanded(
          child: M3EToggleButton(
            value: selected == i,
            onChanged: (_) => setState(() => selected = i),
            shapes: i == 0
                ? M3EButtonGroupDefaults.connectedLeadingButtonShapes()
                : i == ranges.length - 1
                ? M3EButtonGroupDefaults.connectedTrailingButtonShapes()
                : M3EButtonGroupDefaults.connectedMiddleButtonShapes(),
            inMutuallyExclusiveGroup: true, // radio buttons to TalkBack
            child: Text(ranges[i]),
          ),
        ),
    ],
  );
}
```

### Split button

A main action and, 2 apart, a button for the actions related to it,
usually a menu, in filled, tonal, elevated or outlined style. Give both
buttons the same style. A checkable trailing button turns round while
checked, and its arrow turns over with it; pressed, each button's inner
corners grow.

<!-- snippet: kmp/split_button -->
```kotlin
var menuOpen by remember { mutableStateOf(false) }
Box {
    SplitButtonLayout(
        leadingButton = {
            SplitButtonDefaults.LeadingButton(onClick = onSend) {
                Icon(
                    Icons.AutoMirrored.Filled.Send,
                    contentDescription = null,
                    modifier = Modifier.size(SplitButtonDefaults.LeadingIconSize),
                )
                Spacer(Modifier.size(ButtonDefaults.IconSpacing))
                Text("Send")
            }
        },
        // Checked while the menu is open: it turns round, and its arrow
        // turns over.
        trailingButton = {
            SplitButtonDefaults.TrailingButton(
                checked = menuOpen,
                onCheckedChange = { menuOpen = it },
                modifier = Modifier.semantics { contentDescription = "More send options" },
            ) {
                val rotation by animateFloatAsState(if (menuOpen) 180f else 0f)
                Icon(
                    Icons.Filled.KeyboardArrowDown,
                    contentDescription = null,
                    modifier = Modifier
                        .size(SplitButtonDefaults.TrailingIconSize)
                        .graphicsLayer { rotationZ = rotation },
                )
            }
        },
    )
    DropdownMenu(expanded = menuOpen, onDismissRequest = { menuOpen = false }) {
        DropdownMenuItem(
            text = { Text("Schedule send") },
            onClick = {
                menuOpen = false
                onSchedule()
            },
        )
        DropdownMenuItem(
            text = { Text("Save draft") },
            onClick = {
                menuOpen = false
                onSaveDraft()
            },
        )
    }
}
```

<!-- snippet: flutter/split_button -->
```dart
final MenuController menu = MenuController();
bool menuOpen = false;

@override
Widget build(BuildContext context) {
  return M3EDropdownMenu(
    controller: menu,
    onOpen: () => setState(() => menuOpen = true),
    onClose: () => setState(() => menuOpen = false),
    groups: [
      M3EDropdownMenuGroup(
        children: [
          M3EDropdownMenuItem(
            onPressed: widget.onSchedule,
            child: const Text('Schedule send'),
          ),
          M3EDropdownMenuItem(
            onPressed: widget.onSaveDraft,
            child: const Text('Save draft'),
          ),
        ],
      ),
    ],
    child: M3ESplitButtonLayout(
      leadingButton: M3ESplitButtonLeadingButton(
        onPressed: widget.onSend,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(Icons.send, size: M3ESplitButtonDefaults.leadingIconSize),
            Text('Send'),
          ],
        ),
      ),
      // Checked while the menu is open: it turns round, and its arrow
      // turns over.
      trailingButton: M3ESplitButtonTrailingButton(
        value: menuOpen,
        onChanged: (open) => open ? menu.open() : menu.close(),
        semanticLabel: 'More send options',
        child: M3ESplitButtonTrailingIcon(checked: menuOpen),
      ),
    ),
  );
}
```

For the extra small to extra large sizes, give both buttons the height, and
take their shapes, padding, icon sizes and text style from the split
button defaults for that height:

<!-- snippet: kmp/split_button_sizes -->
```kotlin
var expanded by remember { mutableStateOf(false) }
// Both buttons get the medium height, and that size's shapes, padding,
// icon sizes and type.
val height = SplitButtonDefaults.MediumContainerHeight
SplitButtonLayout(
    leadingButton = {
        SplitButtonDefaults.TonalLeadingButton(
            onClick = onShare,
            modifier = Modifier.heightIn(height),
            shapes = SplitButtonDefaults.leadingButtonShapesFor(height),
            contentPadding = SplitButtonDefaults.leadingButtonContentPaddingFor(height),
        ) {
            Icon(
                Icons.Filled.Share,
                contentDescription = null,
                modifier = Modifier.size(SplitButtonDefaults.leadingButtonIconSizeFor(height)),
            )
            Spacer(Modifier.size(ButtonDefaults.iconSpacingFor(height)))
            Text("Share", style = ButtonDefaults.textStyleFor(height))
        }
    },
    trailingButton = {
        SplitButtonDefaults.TonalTrailingButton(
            checked = expanded,
            onCheckedChange = { expanded = it },
            modifier = Modifier
                .heightIn(height)
                .semantics { contentDescription = "Share options" },
            shapes = SplitButtonDefaults.trailingButtonShapesFor(height),
            contentPadding = SplitButtonDefaults.trailingButtonContentPaddingFor(height),
        ) {
            val rotation by animateFloatAsState(if (expanded) 180f else 0f)
            Icon(
                Icons.Filled.KeyboardArrowDown,
                contentDescription = null,
                modifier = Modifier
                    .size(SplitButtonDefaults.trailingButtonIconSizeFor(height))
                    .graphicsLayer { rotationZ = rotation },
            )
        }
    },
)
```

<!-- snippet: flutter/split_button_sizes -->
```dart
bool expanded = false;

@override
Widget build(BuildContext context) {
  // Both buttons get the medium height, and that size's shapes, padding,
  // icon sizes and type.
  const height = M3ESplitButtonDefaults.mediumContainerHeight;
  return M3ESplitButtonLayout(
    leadingButton: SizedBox(
      height: height,
      child: M3ESplitButtonLeadingButton.tonal(
        onPressed: widget.onShare,
        shapes: M3ESplitButtonDefaults.leadingButtonShapesFor(height),
        contentPadding: M3ESplitButtonDefaults.leadingButtonContentPaddingFor(
          height,
        ),
        textStyle: M3ESplitButtonDefaults.textStyleFor(
          Theme.of(context).textTheme,
          height,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: M3ESplitButtonDefaults.iconSpacingFor(height),
          children: [
            Icon(
              Icons.share,
              size: M3ESplitButtonDefaults.leadingButtonIconSizeFor(height),
            ),
            const Text('Share'),
          ],
        ),
      ),
    ),
    trailingButton: SizedBox(
      height: height,
      child: M3ESplitButtonTrailingButton.tonal(
        value: expanded,
        onChanged: (value) => setState(() => expanded = value),
        shapes: M3ESplitButtonDefaults.trailingButtonShapesFor(height),
        contentPadding:
            M3ESplitButtonDefaults.trailingButtonContentPaddingFor(height),
        semanticLabel: 'Share options',
        child: M3ESplitButtonTrailingIcon(
          checked: expanded,
          size: M3ESplitButtonDefaults.trailingButtonIconSizeFor(height),
        ),
      ),
    ),
  );
}
```

### Menu

Material's Expressive menu: one or more cards of items, 2dp apart, that
grow out of the button that opened them. An item does something, is one
choice of several, or turns on and off; a selected one is on
`tertiaryContainer` with rounder corners, and may show a check mark. A
group may have a label. For a stronger look, a vibrant menu is on
`tertiaryContainer` as a whole: `vibrant` in Flutter, the vibrant colours
of `MenuDefaults` in Compose.

In Compose it is Material's own, and you give each group and item the
shapes for its place. The Flutter kit has a port, where they follow from
the lists; picking an item closes it, but for a checkable one, unless
`closeOnActivate` says otherwise. It closes with a tap outside, the back
button or the escape key, and the arrow keys move through it.

<!-- snippet: kmp/dropdown_menu -->
```kotlin
var open by remember { mutableStateOf(false) }
var order by remember { mutableStateOf("Date") }
var totals by remember { mutableStateOf(true) }
val check: @Composable () -> Unit = {
    Icon(Icons.Rounded.Check, contentDescription = null, Modifier.size(MenuDefaults.LeadingIconSize))
}
Box {
    IconButton(onClick = { open = true }) {
        Icon(Icons.Rounded.MoreVert, contentDescription = "More")
    }
    DropdownMenuPopup(expanded = open, onDismissRequest = { open = false }) {
        // Each group is a card, shaped for its place in the menu, as
        // each item is for its place in the group.
        DropdownMenuGroup(shapes = MenuDefaults.groupShape(0, 3)) {
            DropdownMenuItem(
                onClick = {
                    open = false
                    onShare()
                },
                text = { Text("Share") },
                shape = MenuDefaults.standaloneItemShape,
            )
        }
        Spacer(Modifier.height(MenuDefaults.GroupSpacing))
        DropdownMenuGroup(shapes = MenuDefaults.groupShape(1, 3)) {
            MenuDefaults.DropdownMenuGroupLabel { Text("Sort by") }
            val orders = listOf("Date", "Amount")
            orders.forEachIndexed { index, item ->
                SelectableDropdownMenuItem(
                    selected = order == item,
                    onClick = {
                        order = item
                        open = false
                    },
                    text = { Text(item) },
                    shapes = MenuDefaults.itemShape(index, orders.size),
                    selectedLeadingIcon = check,
                )
            }
        }
        Spacer(Modifier.height(MenuDefaults.GroupSpacing))
        DropdownMenuGroup(shapes = MenuDefaults.groupShape(2, 3)) {
            CheckableDropdownMenuItem(
                checked = totals,
                onCheckedChange = { totals = it },
                text = { Text("Show totals") },
                shapes = MenuDefaults.itemShape(0, 1),
                checkedLeadingIcon = check,
            )
        }
    }
}
```

<!-- snippet: flutter/dropdown_menu -->
```dart
final MenuController menu = MenuController();
String order = 'Date';
bool totals = true;

@override
Widget build(BuildContext context) {
  return M3EDropdownMenu(
    controller: menu,
    // Each group is a card; the corners follow from the places.
    groups: [
      M3EDropdownMenuGroup(
        children: [
          M3EDropdownMenuItem(
            onPressed: widget.onShare,
            leadingIcon: const Icon(Icons.share_rounded),
            child: const Text('Share'),
          ),
        ],
      ),
      M3EDropdownMenuGroup(
        children: [
          const M3EDropdownMenuLabel(child: Text('Sort by')),
          for (final item in const ['Date', 'Amount'])
            M3EDropdownMenuItem.selectable(
              selected: order == item,
              onPressed: () => setState(() => order = item),
              selectedLeadingIcon: const Icon(Icons.check_rounded),
              child: Text(item),
            ),
        ],
      ),
      M3EDropdownMenuGroup(
        children: [
          // Stays open, so several can be changed in one go.
          M3EDropdownMenuItem.checkable(
            checked: totals,
            onCheckedChange: (value) => setState(() => totals = value),
            checkedLeadingIcon: const Icon(Icons.check_rounded),
            child: const Text('Show totals'),
          ),
        ],
      ),
    ],
    child: IconButton(
      onPressed: menu.open,
      tooltip: 'More',
      icon: const Icon(Icons.more_vert_rounded),
    ),
  );
}
```

In SwiftUI use iOS's `Menu`, with a `Section` for each group and a `Picker`
or `Toggle` for choices.

### Radio button

One choice of a few that are all in sight. In Compose it is Material's own.
Flutter's `Radio` is drawn 2 smaller than Compose's, so the Flutter kit has
`M3ERadioButton`, which is a `Radio` at Compose's size; the `RadioGroup`
above it holds the choice.

<!-- snippet: kmp/radio_button -->
```kotlin
var period by remember { mutableStateOf("Monthly") }
Column(Modifier.selectableGroup()) {
    listOf("Weekly", "Monthly", "Yearly").forEach { item ->
        // The whole row selects, and is read as one.
        Row(
            Modifier
                .fillMaxWidth()
                .height(48.dp)
                .selectable(selected = period == item, role = Role.RadioButton) { period = item }
                .padding(horizontal = 12.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            RadioButton(selected = period == item, onClick = null)
            Text(item)
        }
    }
}
```

<!-- snippet: flutter/radio_button -->
```dart
String period = 'Monthly';

@override
Widget build(BuildContext context) {
  return RadioGroup<String>(
    groupValue: period,
    onChanged: (value) => setState(() => period = value ?? period),
    child: Column(
      children: [
        for (final item in const ['Weekly', 'Monthly', 'Yearly'])
          // The label selects too, and is read with the button.
          MergeSemantics(
            child: InkWell(
              onTap: () => setState(() => period = item),
              child: Row(
                children: [
                  M3ERadioButton<String>(value: item),
                  Text(item),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
```

In SwiftUI use a `Picker`, inline in a `List`.

## Lists and forms

### Segmented card list

Items stacked in one card with a 28dp outer radius and 3dp gaps between
them instead of dividers. In Compose you give an item count and build each
item; in Flutter you give the children and an optional section `title`.
`M3ESettingRow` (a row that opens something, with an optional icon badge,
a short value and a chevron) and `M3EToggleRow` (a whole row that is one
switch: one tap target that screen readers hear as a switch named by its
title) are made for it, and for the bottom sheet. Both play a selection
haptic.

To disable a row:

- Compose: `enabled = false`.
- Flutter: a null `onTap` (setting row) or `onChanged` (toggle row).
- SwiftUI: `disabled(_:)`.

Compose and Flutter then draw every part of the row in Material's disabled
list-item colour (onSurface at 38%), badge included, and the switch in its
own disabled colours. SwiftUI draws the row's text in the tertiary colour
and its badge at half opacity. A disabled toggle row still reports whether
it is on.

<!-- snippet: kmp/segmented_card_list -->
```kotlin
var reminders by remember { mutableStateOf(true) }
M3ESegmentedCardList(itemCount = 2) { index ->
    when (index) {
        0 -> M3ESettingRow(
            title = "Currency",
            onClick = openCurrencyPicker,
            icon = Icons.Rounded.Payments,
            trailingText = "USD",
        )
        else -> M3EToggleRow(
            title = "Daily reminder",
            checked = reminders,
            onCheckedChange = { reminders = it },
            icon = Icons.Rounded.Notifications,
        )
    }
}
```

<!-- snippet: flutter/setting_rows -->
```dart
bool reminders = true;

@override
Widget build(BuildContext context) {
  return M3ESegmentedCardList(
    children: [
      M3ESettingRow(
        title: 'Currency',
        onTap: widget.openCurrencyPicker,
        icon: Icons.payments_rounded,
        trailingText: 'USD',
      ),
      M3EToggleRow(
        title: 'Daily reminder',
        value: reminders,
        onChanged: (value) => setState(() => reminders = value),
        icon: Icons.notifications_rounded,
      ),
    ],
  );
}
```

In SwiftUI the rows are iOS's inset grouped rows, parted by hairline
separators instead of gaps, and any view can be one. The kit's rows also
fit a `List` or `Form` section of SwiftUI's own. `M3EToggleRow` toggles on
its switch, as in Settings, and VoiceOver hears the whole row as the
switch.

<!-- snippet: swift/segmented_card_list -->
```swift
@State private var reminders = true

var body: some View {
    M3ESegmentedCardList {
        M3ESettingRow("Currency", value: Text("USD"), systemImage: "dollarsign.circle.fill") {
            openCurrencyPicker()
        }
        M3EToggleRow("Daily reminder", systemImage: "bell.fill", isOn: $reminders)
    }
}
```

Any widget can be an item, Material's `ListTile` too:

<!-- snippet: flutter/segmented_card_list -->
```dart
return M3ESegmentedCardList(
  title: 'General',
  children: [
    ListTile(
      leading: const Icon(Icons.payments_rounded),
      title: const Text('Currency'),
      trailing: const Text('USD'),
      onTap: openCurrencyPicker,
    ),
    const ListTile(
      leading: Icon(Icons.language_rounded),
      title: Text('Language'),
      trailing: Text('English'),
    ),
  ],
);
```

### List items

Material's Expressive list item: a headline with an optional overline,
supporting text, and content at the start and the end. It is 56, 72 or 88dp
tall by its lines, and may be plain, clickable, one choice of several or
checkable. Its corners round from 4dp to 16 while it is pressed, focused or
selected, and to 12 under a mouse. In Compose it is Material's own; the
Flutter kit has a port, with a constructor for each kind (`M3EListItem`,
`.selectable`, `.checkable`).

A segmented item is one of a list of connected cards, 2dp apart, whose
outer corners are 16dp: give it `segmentedShapes` for its place in the
list. Its fill is `surface`, for a page or sheet in `surfaceContainer`; on
a `surface` page, give it another container colour. This is Material's
design; `M3ESegmentedCardList` above is the kit's own.

<!-- snippet: kmp/list_item -->
```kotlin
val accounts = listOf("Checking", "Savings", "Cash")
var account by remember { mutableStateOf(accounts.first()) }
Column(
    modifier = Modifier.selectableGroup(),
    verticalArrangement = Arrangement.spacedBy(ListItemDefaults.SegmentedGap),
) {
    accounts.forEachIndexed { index, name ->
        SegmentedListItem(
            selected = account == name,
            onClick = { account = name },
            shapes = ListItemDefaults.segmentedShapes(index, accounts.size),
            leadingContent = { Icon(Icons.Rounded.Star, contentDescription = null) },
            supportingContent = { Text("Account ${index + 1}") },
        ) {
            Text(name)
        }
    }
}
```

<!-- snippet: flutter/list_item -->
```dart
static const accounts = ['Checking', 'Savings', 'Cash'];
String account = accounts.first;

@override
Widget build(BuildContext context) {
  return Column(
    spacing: M3EListItemDefaults.segmentedGap,
    children: [
      for (final (index, name) in accounts.indexed)
        M3ESegmentedListItem.selectable(
          shapes: M3EListItemDefaults.segmentedShapes(index, accounts.length),
          selected: account == name,
          onPressed: () => setState(() => account = name),
          leading: const Icon(Icons.account_balance_wallet_rounded),
          supporting: Text('Account ${index + 1}'),
          content: Text(name),
        ),
    ],
  );
}
```

In SwiftUI use iOS's `List`, or the kit's `M3ESegmentedCardList` with its
rows.

### Swipe to dismiss

A list item that is swiped sideways to delete or archive it, with an icon
behind it. Let go far enough, or flung, it slides out and the app is told;
otherwise it slides back.

In Compose it is Material's own, and the list closes the gap with
`animateItem`. The Flutter kit's port can do that itself with `collapse`.
When the swipe only did something to the item, bring it back with `reset()`,
on the state in Compose and on `M3ESwipeToDismissBoxState` in Flutter.

Someone on a screen reader can't swipe: offer the same action another way
too, such as from a menu.

<!-- snippet: kmp/swipe_to_dismiss -->
```kotlin
val entries = remember { mutableStateListOf("Coffee", "Lunch", "Taxi") }
LazyColumn {
    items(entries, key = { it }) { entry ->
        val state = rememberSwipeToDismissBoxState()
        SwipeToDismissBox(
            state = state,
            enableDismissFromStartToEnd = false,
            onDismiss = { entries -= entry },
            backgroundContent = {
                // Coloured once letting go would delete.
                val color = when (state.targetValue) {
                    SwipeToDismissBoxValue.Settled -> MaterialTheme.colorScheme.surfaceContainerHighest
                    else -> MaterialTheme.colorScheme.errorContainer
                }
                Box(
                    Modifier.fillMaxSize().background(color).padding(horizontal = 24.dp),
                    contentAlignment = Alignment.CenterEnd,
                ) {
                    Icon(Icons.Rounded.Delete, contentDescription = null)
                }
            },
            modifier = Modifier.animateItem(), // the rest of the list moves up
        ) {
            ListItem(Modifier.fillMaxWidth()) { Text(entry) }
        }
    }
}
```

<!-- snippet: flutter/swipe_to_dismiss -->
```dart
final List<String> entries = ['Coffee', 'Lunch', 'Taxi'];

@override
Widget build(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  return ListView(
    children: [
      for (final entry in entries)
        M3ESwipeToDismissBox(
          key: ValueKey(entry), // the item's own, not its place
          enableStartToEnd: false,
          collapse: true,
          onDismiss: (_) => setState(() => entries.remove(entry)),
          backgroundBuilder: (context, direction, target) => ColoredBox(
            // Coloured once letting go would delete.
            color: target == M3ESwipeToDismissValue.settled
                ? cs.surfaceContainerHighest
                : cs.errorContainer,
            child: const Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Icon(Icons.delete_rounded),
              ),
            ),
          ),
          child: M3EListItem(content: Text(entry)),
        ),
    ],
  );
}
```

In SwiftUI use iOS's `swipeActions` on a row of a `List`.

### Text fields

The kit's fields are recessed (`insetSurfaceColor`, 18dp corners) with no
border until focused, then Compose's 2dp `primary` border.

In Compose and Flutter they are components. The label sits 6dp above the
field and names it for assistive tech; the supporting text sits 4dp under
it. `M3EAmountField` types in the `amountInput` style (with tabular
figures) after a currency symbol, centred on the line, and asks for a
decimal keyboard. In error the border, the cursor, the label and the
supporting text turn `error`, and assistive tech hears "Invalid input"
(输入无效, 輸入內容無效) after the field. The app owns the text: each edit
goes to `onValueChange` (Flutter: `onChanged`), and the field shows the
`value` the app then has, so the app may reject or trim an edit.

For a Flutter field of your own (a `TextFormField`, or other options of
`TextField`), `M3EInputDecoration` gives any `TextField` the same container
and borders; its `labelText` is Flutter's own floating label. A decoration
cannot set the text style, so give the field `body`, or `amountInput` for
an amount, yourself.

Flutter keeps 3dp beside a field's text for its cursor, in any text field.
Right to left, that space falls at the text's start, so typed text sits
3dp further in than the hint, where Compose lines the two up.

In SwiftUI they are components, drawn as iOS's text fields in a grouped
row: no surface or outline, the label above in the secondary colour, and a
red mark at the end in error, when VoiceOver also hears "Invalid input"
(输入无效, 輸入內容無效) after the field's text, as TalkBack hears Compose's
words for a field in error. `M3EAmountField` opens the decimal keyboard;
set another field's keyboard with SwiftUI's own modifiers
(`keyboardType(_:)`).

To disable a field:

- Compose and Flutter: `enabled = false` (`enabled: false`).
- Flutter, with `M3EInputDecoration`: `enabled: false` on the `TextField`.
- SwiftUI: `disabled(_:)`.

A disabled field can't be edited and keeps its container. Its text, label,
placeholder, currency symbol, supporting text and icons are drawn in
Material's disabled colour (onSurface at 38%); in SwiftUI they are drawn in
the tertiary colour.

The disabled colour also replaces the error colour, and the error border
goes. Only a `TextField` with `M3EInputDecoration` and an `errorText` keeps
its error border and error text when disabled, because a decoration can't
change those by state. There the text dims only when the field's style has
no colour of its own. The kit's styles have none, so `body` and
`amountInput` dim; a style with a colour doesn't.

The amount's placeholder (in Flutter, `M3EInputDecoration.amount`'s
`hintText`; in SwiftUI, `M3EAmountField`'s `prompt`) is by default a zero
with two decimals as the locale writes numbers: "0.00" in English, "0,00"
in German, so it shows the separator the decimal keyboard offers. Compose
takes the composition's locale on Android and the region format on iOS,
Flutter the app's locale, SwiftUI the environment's.
`M3EAmountFieldDefaults.placeholder()`,
`M3EInputDecoration.defaultAmountHint(context)` and
`M3EAmountField.defaultPrompt(in: locale)` give the same zero for a field
of your own.

`M3EFormCard` groups fields in a `surfaceContainerLow` card with the kit's
card radius, under an optional title and trailing action. Its content is a
column: space the fields yourself. In SwiftUI it is an inset grouped
section: its views are rows, parted by separators, with the title over the
card and an optional footer under it.

<!-- snippet: kmp/form -->
```kotlin
var amount by remember { mutableStateOf("") }
var note by remember { mutableStateOf("") }
M3EFormCard(title = "New expense") {
    M3EAmountField(
        value = amount,
        onValueChange = { amount = it },
        label = "Amount",
        currencySymbol = "€",
    )
    Spacer(Modifier.height(12.dp))
    M3EInputField(
        value = note,
        onValueChange = { note = it },
        label = "Note",
        placeholder = "What was it for?",
    )
}
```

<!-- snippet: flutter/form -->
```dart
String amount = '';
String note = '';

@override
Widget build(BuildContext context) {
  return M3EFormCard(
    title: 'New expense',
    child: Column(
      children: [
        M3EAmountField(
          value: amount,
          onChanged: (text) => setState(() => amount = text),
          labelText: 'Amount',
          currencySymbol: '€',
        ),
        const SizedBox(height: 12),
        M3EInputField(
          value: note,
          onChanged: (text) => setState(() => note = text),
          labelText: 'Note',
          hintText: 'What was it for?',
        ),
      ],
    ),
  );
}
```

<!-- snippet: swift/form -->
```swift
@State private var amount = ""
@State private var note = ""

var body: some View {
    M3EFormCard("New expense") {
        M3EAmountField("Amount", text: $amount, currencySymbol: "€")
        M3EInputField("Note", text: $note, prompt: Text("What was it for?"))
    }
}
```

### Search bar

A borderless search capsule. The query you pass in is what it shows, so the
app can reject or trim an edit. The placeholder (Compose `placeholder`,
Flutter `hintText`, SwiftUI `prompt`; by default "Search..." or 搜索, 搜尋)
also names the field for assistive tech, and a clear button appears once
there is a query. The keyboard's action key reads Search, and pressing it
calls `onSearch` with the query.

To disable the bar, pass `enabled = false` in Compose, `enabled: false` in
Flutter, or apply `disabled(_:)` in SwiftUI. The field can't be edited and
the clear button can't be tapped. The capsule stays, and the icons, text
and placeholder are drawn in the disabled colour (tertiary in SwiftUI,
where the glass also stops responding to touch).

<!-- snippet: kmp/search_bar -->
```kotlin
var query by remember { mutableStateOf("") }
M3ESearchBar(
    query = query,
    onQueryChange = { query = it },
    placeholder = "Search entries",
)
```

<!-- snippet: flutter/search_bar -->
```dart
String query = '';

@override
Widget build(BuildContext context) {
  return M3ESearchBar(
    query: query,
    onChanged: (value) => setState(() => query = value),
    hintText: 'Search entries',
  );
}
```

In SwiftUI it is iOS's search field, a Liquid Glass capsule, for a field
in the page's content; for one in the navigation bar, use SwiftUI's
`.searchable`.

<!-- snippet: swift/search_bar -->
```swift
@State private var query = ""

var body: some View {
    M3ESearchBar(text: $query, prompt: Text("Search entries"))
}
```

### Search that opens

`M3ESearchView` is a search bar that opens into a search of its own. On a
phone it goes to the top of a page over the app, with the keyboard, and what
you give it comes under it. In a window at least 600dp wide and 480dp high it
stays where it is, and its content drops down from it; `docked` decides it
yourself.

The app has the query and whether the search is open. Back, the arrow in the
bar, and in a wide window a tap outside ask it to close; a choice closes it by
your setting `expanded` to false. For a field that filters the page it is on,
use the search bar above.

In the KMP kit it is Compose's `SearchBar` with its
`ExpandedFullScreenContainedSearchBar` and `ExpandedDockedSearchBarWithGap`,
put together; the Flutter kit's is a port of them. In SwiftUI use iOS's own
`searchable`.

<!-- snippet: kmp/search_view -->
```kotlin
var query by remember { mutableStateOf("") }
var searching by remember { mutableStateOf(false) }
M3ESearchView(
    query = query,
    onQueryChange = { query = it },
    expanded = searching,
    onExpandedChange = { searching = it },
    placeholder = "Search places",
) {
    LazyColumn {
        items(places.filter { it.contains(query, ignoreCase = true) }) { place ->
            Text(
                text = place,
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable {
                        query = place
                        searching = false
                    }
                    .padding(16.dp),
            )
        }
    }
}
```

<!-- snippet: flutter/search_view -->
```dart
String query = '';
bool searching = false;

@override
Widget build(BuildContext context) {
  final found = places.where(
    (place) => place.toLowerCase().contains(query.toLowerCase()),
  );
  return M3ESearchView(
    query: query,
    onChanged: (value) => setState(() => query = value),
    expanded: searching,
    onExpandedChanged: (open) => setState(() => searching = open),
    hintText: 'Search places',
    child: ListView(
      children: [
        for (final place in found)
          ListTile(
            title: Text(place),
            onTap: () => setState(() {
              query = place;
              searching = false;
            }),
          ),
      ],
    ),
  );
}
```

## Navigation

### Bottom navigation

`M3ENavBar` shows the same destinations in one of two bars:

- **Floating** (the default): the kit's own capsule, whose indicator pill
  can be dragged across destinations and switches on release. It floats
  over the content, so place it yourself: at the bottom of a `Box` or
  `Stack`, clear of the system navigation bar.
- **Standard**: Material's own Expressive bar (`ShortNavigationBar`). It
  spans the width and pads itself for the system inset: put it in the
  scaffold's bottom bar.

In Flutter, the destinations are a list of `M3ENavDestination`:

<!-- snippet: flutter/nav_destinations -->
```dart
const destinations = [
  M3ENavDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    label: 'Home',
  ),
  M3ENavDestination(
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart_rounded,
    label: 'Stats',
  ),
  M3ENavDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
    label: 'Settings',
  ),
];
```

The floating bar, over a tab stack (below):

<!-- snippet: kmp/nav_bar -->
```kotlin
val destinations = listOf(
    M3ENavDestination("Home", Icons.Outlined.Home, selectedIcon = Icons.Rounded.Home),
    M3ENavDestination("Stats", Icons.Outlined.BarChart, selectedIcon = Icons.Rounded.BarChart),
    M3ENavDestination("Settings", Icons.Outlined.Settings, selectedIcon = Icons.Rounded.Settings),
)
var tab by rememberSaveable { mutableIntStateOf(0) }
Box(Modifier.fillMaxSize()) {
    M3ESpringSlideTabStack(currentIndex = tab, tabCount = destinations.size) { index ->
        Text(destinations[index].label, Modifier.padding(24.dp))
    }
    M3ENavBar(
        currentIndex = tab,
        destinations = destinations,
        onDestinationSelected = { tab = it },
        modifier = Modifier
            .align(Alignment.BottomCenter)
            .navigationBarsPadding()
            .padding(16.dp),
    )
}
```

<!-- snippet: flutter/nav_bar -->
```dart
int tab = 0;

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Stack(
      children: [
        M3ESpringSlideTabStack(
          currentIndex: tab,
          children: [
            for (final destination in destinations)
              Center(child: Text('${destination.label} page')),
          ],
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: M3ENavBar(
                currentIndex: tab,
                destinations: destinations,
                onDestinationSelected: (index) => setState(() => tab = index),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
```

In SwiftUI both bars are the system tab bar (`TabView`), floating in
Liquid Glass: iOS has one tab bar, so `variant` does not change the look.
It keeps the haptic apart, as in the other kits: picking another tab plays
a selection haptic with the floating bar, and none with the standard one.
`M3ENavBar` holds the pages too, as `TabView` does, and keeps each page's
state while another tab is shown. A destination's icon is an SF Symbol,
whose filled variant the tab bar draws by itself where it has one.

<!-- snippet: swift/nav_bar -->
```swift
private let destinations = [
    M3ENavDestination("Home", systemImage: "house"),
    M3ENavDestination("Stats", systemImage: "chart.bar"),
    M3ENavDestination("Settings", systemImage: "gearshape"),
]
@State private var tab = 0

var body: some View {
    // The system tab bar, floating in Liquid Glass over the pages.
    M3ENavBar(selection: $tab, destinations: destinations) { index in
        destinations[index].label // the page of the destination at index
    }
}
```

The standard bar:

<!-- snippet: kmp/nav_bar_standard -->
```kotlin
var tab by rememberSaveable { mutableIntStateOf(0) }
Scaffold(
    bottomBar = {
        M3ENavBar(
            currentIndex = tab,
            destinations = destinations,
            onDestinationSelected = { tab = it },
            variant = M3ENavBarVariant.Standard,
        )
    },
) { padding ->
    Text(destinations[tab].label, Modifier.padding(padding))
}
```

<!-- snippet: flutter/nav_bar_standard -->
```dart
int tab = 0;

@override
Widget build(BuildContext context) {
  return Scaffold(
    body: Center(child: Text('${destinations[tab].label} page')),
    bottomNavigationBar: M3ENavBar(
      variant: M3ENavBarVariant.standard,
      currentIndex: tab,
      destinations: destinations,
      onDestinationSelected: (index) => setState(() => tab = index),
    ),
  );
}
```

The floating bar does not report a tap on the current destination; the
standard bar does, as Compose's does. `onPreviewIndexChanged` reports the
destination under the pill while it is dragged.

`floatingStyle` (an `M3EShellNavBarStyle`) changes the floating bar's
colours and sizes and turns dragging, haptics or the current destination's
label off; `M3EShellNavBar` takes the same as `style`. Colours left unset
follow the theme, and the defaults are the bar as it is. The standard bar
keeps Material's look. The SwiftUI kit has neither the style nor
`onPreviewIndexChanged`: the system tab bar takes the theme's tint for its
selection and nothing else, and does not report the tab under a drag
before it is released.

<!-- snippet: kmp/nav_bar_style -->
```kotlin
var tab by rememberSaveable { mutableIntStateOf(0) }
M3ENavBar(
    currentIndex = tab,
    destinations = destinations,
    onDestinationSelected = { tab = it },
    floatingStyle = M3EShellNavBarStyle(
        containerColor = MaterialTheme.colorScheme.surfaceContainerHigh,
        showSelectedLabel = false, // icons only; each keeps its name for screen readers
        enableDrag = false, // taps only
    ),
)
```

In Flutter, `M3EShortNavigationBar` can be used on its own, with Compose's
options.

### Navigation for any window

`M3ENavigationSuiteScaffold` is a page with its navigation, chosen by the
window as Material's `NavigationSuiteScaffold` chooses: a bar at the
bottom of a window under 600 wide, a bar with its labels beside the icons
in a wide window under 480 high (or a foldable half open with its fold
across), and the wide navigation rail beside the page otherwise. It
follows the window as it is resized or folded. On a phone it shows the
kit's floating bar (as `M3ENavBar` does), floating over the page, so leave
room for it at the bottom; with `variant` set to standard it shows
Material's bar below the page instead. Pass a type to choose the
navigation yourself.

<!-- snippet: kmp/navigation_suite -->
```kotlin
var tab by rememberSaveable { mutableIntStateOf(0) }
// The floating bar on a phone, Material's rail on a tablet or desktop.
M3ENavigationSuiteScaffold(
    currentIndex = tab,
    destinations = destinations,
    onDestinationSelected = { tab = it },
) {
    Text(destinations[tab].label, Modifier.padding(24.dp))
}
```

<!-- snippet: flutter/navigation_suite -->
```dart
int tab = 0;

@override
Widget build(BuildContext context) {
  // The floating bar on a phone, Material's rail on a tablet or desktop.
  return M3ENavigationSuiteScaffold(
    currentIndex: tab,
    destinations: destinations,
    onDestinationSelected: (index) => setState(() => tab = index),
    body: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(destinations[tab].label),
    ),
  );
}
```

In SwiftUI it is a `TabView` in the `.sidebarAdaptable` style: the tab bar
on iPhone and in a narrow iPad window, and in a wide iPad window a tab bar
at the top that the reader can turn into a sidebar. iOS picks the
navigation from the window, so there is no type or variant to pass. As
Material's suite in the other kits, it plays no haptic when the reader
picks a destination.

<!-- snippet: swift/navigation_suite -->
```swift
@State private var tab = 0

var body: some View {
    // The tab bar on iPhone; on iPad, a tab bar that turns into a sidebar.
    M3ENavigationSuiteScaffold(selection: $tab, destinations: destinations) { index in
        destinations[index].label
    }
}
```

### Wide navigation rail

A navigation rail for tablets and desktops. Collapsed it is 96 wide with
the labels under the icons; expanded it springs to 220–360 wide with the
labels beside them, and the items follow. The app holds whether it is
expanded (in Compose, a `WideNavigationRailState`), for example toggled by
a menu button in the header. Put it at the start of a row, with the page
taking the rest of the width.

<!-- snippet: kmp/wide_navigation_rail -->
```kotlin
val state = rememberWideNavigationRailState()
val scope = rememberCoroutineScope()
val expanded = state.targetValue == WideNavigationRailValue.Expanded
var selected by rememberSaveable { mutableIntStateOf(0) }
Row {
    WideNavigationRail(
        state = state,
        header = {
            // Centers the button on the collapsed rail.
            IconButton(
                onClick = { scope.launch { state.toggle() } },
                modifier = Modifier.padding(start = 24.dp),
            ) {
                Icon(
                    if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                    contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                )
            }
        },
    ) {
        destinations.forEachIndexed { index, destination ->
            WideNavigationRailItem(
                selected = selected == index,
                onClick = { selected = index },
                icon = {
                    Icon(
                        if (selected == index) destination.selectedIcon else destination.icon,
                        contentDescription = null,
                    )
                },
                // Below the icon while collapsed, beside it while expanded.
                label = { Text(destination.label) },
                railExpanded = expanded,
            )
        }
    }
    Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
        Text(destinations[selected].label)
    }
}
```

<!-- snippet: flutter/wide_navigation_rail -->
```dart
bool expanded = false;
int selected = 0;

@override
Widget build(BuildContext context) {
  return Row(
    children: [
      M3EWideNavigationRail(
        expanded: expanded,
        header: Padding(
          // Centers the button on the collapsed rail.
          padding: const EdgeInsetsDirectional.only(start: 24),
          child: IconButton(
            tooltip: expanded ? 'Collapse rail' : 'Expand rail',
            onPressed: () => setState(() => expanded = !expanded),
            icon: expanded
                // Mirrored right to left, as Compose's AutoMirrored icon.
                ? Transform.flip(
                    flipX: Directionality.of(context) == TextDirection.rtl,
                    child: const Icon(Icons.menu_open),
                  )
                : const Icon(Icons.menu),
          ),
        ),
        children: [
          for (final (index, (icon, selectedIcon, label))
              in destinations.indexed)
            M3EWideNavigationRailItem(
              selected: selected == index,
              onTap: () => setState(() => selected = index),
              icon: Icon(selected == index ? selectedIcon : icon),
              // Below the icon while collapsed, beside it while expanded.
              label: Text(label),
            ),
        ],
      ),
      Expanded(child: Center(child: Text(destinations[selected].$3))),
    ],
  );
}
```

The modal rail sits in the layout like a collapsed rail; expanded, it opens
over the page above a scrim, and the layout stays as it was. A tap on the
scrim, Escape or back closes it: in Compose they collapse the rail's
state, in Flutter they call `onDismissRequest`, which rebuilds the rail
with `expanded` false.

<!-- snippet: kmp/modal_wide_navigation_rail -->
```kotlin
val state = rememberWideNavigationRailState()
val scope = rememberCoroutineScope()
val expanded = state.targetValue == WideNavigationRailValue.Expanded
var selected by rememberSaveable { mutableIntStateOf(0) }
Row {
    // Collapsed, it is a rail in the row; expanded, it opens over the
    // screen, above a scrim, and the row doesn't change. A tap on the
    // scrim, Escape or back collapses it.
    ModalWideNavigationRail(
        state = state,
        header = {
            IconButton(
                onClick = { scope.launch { state.toggle() } },
                modifier = Modifier.padding(start = 24.dp),
            ) {
                Icon(
                    if (expanded) Icons.AutoMirrored.Filled.MenuOpen else Icons.Filled.Menu,
                    contentDescription = if (expanded) "Collapse rail" else "Expand rail",
                )
            }
        },
    ) {
        destinations.forEachIndexed { index, destination ->
            WideNavigationRailItem(
                selected = selected == index,
                onClick = {
                    selected = index
                    scope.launch { state.collapse() }
                },
                icon = {
                    Icon(
                        if (selected == index) destination.selectedIcon else destination.icon,
                        contentDescription = null,
                    )
                },
                label = { Text(destination.label) },
                railExpanded = expanded,
            )
        }
    }
    Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
        Text(destinations[selected].label)
    }
}
```

<!-- snippet: flutter/modal_wide_navigation_rail -->
```dart
bool expanded = false;
int selected = 0;

@override
Widget build(BuildContext context) {
  return Row(
    children: [
      // Collapsed, it is a rail in the row; expanded, it opens over the
      // screen, above a scrim, and the row doesn't change.
      M3EModalWideNavigationRail(
        expanded: expanded,
        // A tap on the scrim, Escape or back.
        onDismissRequest: () => setState(() => expanded = false),
        header: Padding(
          padding: const EdgeInsetsDirectional.only(start: 24),
          child: IconButton(
            tooltip: expanded ? 'Collapse rail' : 'Expand rail',
            onPressed: () => setState(() => expanded = !expanded),
            icon: expanded
                // Mirrored right to left, as Compose's AutoMirrored icon.
                ? Transform.flip(
                    flipX: Directionality.of(context) == TextDirection.rtl,
                    child: const Icon(Icons.menu_open),
                  )
                : const Icon(Icons.menu),
          ),
        ),
        children: [
          for (final (index, (icon, selectedIcon, label))
              in destinations.indexed)
            M3EWideNavigationRailItem(
              selected: selected == index,
              onTap: () => setState(() {
                selected = index;
                expanded = false;
              }),
              icon: Icon(selected == index ? selectedIcon : icon),
              label: Text(label),
            ),
        ],
      ),
      Expanded(child: Center(child: Text(destinations[selected].$3))),
    ],
  );
}
```

With `hideOnCollapse` it takes no room while collapsed: it slides in from
the start edge when expanded, for example from an app bar's menu button,
and can be swiped away.

<!-- snippet: kmp/dismissible_modal_wide_navigation_rail -->
```kotlin
val state = rememberWideNavigationRailState()
val scope = rememberCoroutineScope()
var selected by rememberSaveable { mutableIntStateOf(0) }
Scaffold(
    topBar = {
        TopAppBar(
            title = { Text(destinations[selected].label) },
            navigationIcon = {
                IconButton(onClick = { scope.launch { state.expand() } }) {
                    Icon(Icons.Filled.Menu, contentDescription = "Open navigation")
                }
            },
        )
    },
) { padding ->
    Row(Modifier.padding(padding)) {
        // Offscreen while collapsed: it takes no room, slides in when
        // expanded, and swipes out towards its edge.
        ModalWideNavigationRail(state = state, hideOnCollapse = true) {
            destinations.forEachIndexed { index, destination ->
                WideNavigationRailItem(
                    selected = selected == index,
                    onClick = {
                        selected = index
                        scope.launch { state.collapse() }
                    },
                    icon = {
                        Icon(
                            if (selected == index) destination.selectedIcon else destination.icon,
                            contentDescription = null,
                        )
                    },
                    label = { Text(destination.label) },
                    // It only ever shows expanded.
                    railExpanded = true,
                )
            }
        }
        Box(Modifier.weight(1f).fillMaxHeight(), contentAlignment = Alignment.Center) {
            Text(destinations[selected].label)
        }
    }
}
```

<!-- snippet: flutter/dismissible_modal_wide_navigation_rail -->
```dart
bool expanded = false;
int selected = 0;

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: 'Open navigation',
        onPressed: () => setState(() => expanded = true),
        icon: const Icon(Icons.menu),
      ),
      title: Text(destinations[selected].$3),
    ),
    body: Row(
      children: [
        // Offscreen while collapsed: it takes no room, slides in when
        // expanded, and swipes out towards its edge.
        M3EModalWideNavigationRail(
          expanded: expanded,
          hideOnCollapse: true,
          onDismissRequest: () => setState(() => expanded = false),
          children: [
            for (final (index, (icon, selectedIcon, label))
                in destinations.indexed)
              M3EWideNavigationRailItem(
                selected: selected == index,
                onTap: () => setState(() {
                  selected = index;
                  expanded = false;
                }),
                icon: Icon(selected == index ? selectedIcon : icon),
                label: Text(label),
              ),
          ],
        ),
        Expanded(child: Center(child: Text(destinations[selected].$3))),
      ],
    ),
  );
}
```

### Drag handle

The handle between two panes that the user drags to resize them: a thin
outlined pill, 4 by 48, which widens to 12 by 52 while pressed or dragged,
in a 48 touch target. The app moves the split as it is dragged: Compose's
handle only draws, and takes the drag from a `draggable` modifier that
shares its interaction source; Flutter's reports it to `onDragUpdate`. Give
it a label and an action for screen readers to move the split without
dragging (in Compose, a `semantics` modifier with an `onClick`; in
Flutter, `semanticLabel` and `onPressed`, which a tap also runs).

<!-- snippet: kmp/vertical_drag_handle -->
```kotlin
// The list pane's share of the width.
var split by remember { mutableFloatStateOf(0.5f) }
BoxWithConstraints {
    val listWidth = maxWidth * split
    val widthPx = constraints.maxWidth.toFloat()
    // The handle draws its pressed and dragged looks from the drag's
    // interactions.
    val interactionSource = remember { MutableInteractionSource() }
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text("Inbox", Modifier.width(listWidth))
        VerticalDragHandle(
            modifier = Modifier
                .draggable(
                    state = rememberDraggableState { delta ->
                        split = (split + delta / widthPx).coerceIn(0.2f, 0.8f)
                    },
                    orientation = Orientation.Horizontal,
                    interactionSource = interactionSource,
                )
                // Screen reader users move the split by steps instead.
                .semantics {
                    contentDescription = "Resize panes"
                    onClick {
                        split = if (split < 0.65f) split + 0.15f else 0.35f
                        true
                    }
                },
            interactionSource = interactionSource,
        )
        Text("Message", Modifier.weight(1f))
    }
}
```

<!-- snippet: flutter/vertical_drag_handle -->
```dart
/// The list pane's share of the width.
double split = 0.5;

@override
Widget build(BuildContext context) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      return Row(
        children: [
          SizedBox(width: width * split, child: const Text('Inbox')),
          M3EVerticalDragHandle(
            semanticLabel: 'Resize panes',
            onDragUpdate: (details) => setState(() {
              split = (split + details.delta.dx / width).clamp(0.2, 0.8);
            }),
            // Screen reader users move the split by steps instead.
            onPressed: () =>
                setState(() => split = split < 0.65 ? split + 0.15 : 0.35),
          ),
          const Expanded(child: Text('Message')),
        ],
      );
    },
  );
}
```

### Tabs

Material's tabs, for the sections of a page. In a primary row the indicator
is as wide as the label; a secondary row, for parts of a section, has it as
wide as the tab. Either springs to the tab that is selected. When the tabs
don't fit, a scrollable row keeps the selected one in the middle.

In Compose they are Material's own: `PrimaryTabRow`, `SecondaryTabRow`,
`PrimaryScrollableTabRow` and `SecondaryScrollableTabRow`, with `Tab` or
`LeadingIconTab`. The Flutter kit has a port with the same four forms,
`M3ETabRow`, `.secondary`, `.scrollable` and `.secondaryScrollable`. It takes
a `TabController` where Flutter's `TabBar` does, so it works with a
`TabBarView`, and as an app bar's `bottom`.

As in Compose, a tab that isn't selected has the selected one's colour. For
the quieter `onSurfaceVariant` of Material's guidelines, pass
`unselectedContentColor` to Compose's `Tab`, or `unselectedColor` to
`M3ETabRow`.

<!-- snippet: kmp/tabs -->
```kotlin
val tabs = listOf("Expenses", "Income", "Transfers")
val pager = rememberPagerState { tabs.size }
val scope = rememberCoroutineScope()
Column {
    PrimaryTabRow(selectedTabIndex = pager.currentPage) {
        tabs.forEachIndexed { index, tab ->
            Tab(
                selected = pager.currentPage == index,
                onClick = { scope.launch { pager.animateScrollToPage(index) } },
                text = { Text(tab) },
            )
        }
    }
    HorizontalPager(pager, Modifier.weight(1f)) { page ->
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Text("No ${tabs[page].lowercase()}")
        }
    }
}
```

<!-- snippet: flutter/tabs -->
```dart
return const DefaultTabController(
  length: 3,
  child: Column(
    children: [
      M3ETabRow(
        tabs: [
          M3ETab(text: Text('Expenses')),
          M3ETab(text: Text('Income')),
          M3ETab(text: Text('Transfers')),
        ],
      ),
      Expanded(
        child: TabBarView(
          children: [
            Center(child: Text('No expenses')),
            Center(child: Text('No income')),
            Center(child: Text('No transfers')),
          ],
        ),
      ),
    ],
  ),
);
```

In SwiftUI use a segmented `Picker`, or the kit's
[pill segmented control](#pill-segmented-control).

### Tab stack

Shows one tab at a time and slides between them with a spring, straight
from one tab to another, however far apart. A tab is built the first time
it is shown and then kept, with its state and scroll position.

In SwiftUI the system tab bar (`M3ENavBar` and the others) holds its own
pages and switches them at once, as iOS's tab bars do; the tab stack is for
pages switched by a control of the app's, such as a segmented control. The
tab bar's pages read the same values as the stack's, below.

Hidden tabs stay built, so their continuous animations would keep running.
The kit stops its own there. In Flutter a hidden tab is under
`TickerMode(enabled: false)`, which stops your `AnimationController`s too;
in Compose, read `LocalM3ETabActive` to pause your own work, and in SwiftUI
`m3eTabActive` from the environment:

<!-- snippet: kmp/tab_active -->
```kotlin
val active = LocalM3ETabActive.current // false while this tab is hidden
LaunchedEffect(active) {
    while (active) {
        refreshClock()
        delay(1_000)
    }
}
```

<!-- snippet: swift/tab_active -->
```swift
@Environment(\.m3eTabActive) private var isActive // false while this tab is hidden
@State private var now = Date.now

var body: some View {
    Text(now.formatted(date: .omitted, time: .standard))
        .task(id: isActive) {
            // Restarts as the tab is shown or hidden; ticks only while shown.
            while isActive, !Task.isCancelled {
                now = .now
                try? await Task.sleep(for: .seconds(1))
            }
        }
}
```

Each time a tab becomes current again, a counter goes up
(`LocalM3ETabActivationTick` in Compose, `M3ETabActivationScope` in
Flutter, `m3eTabActivationTick` in SwiftUI): the Flutter and KMP kits'
badges replay their pop on it.

### FAB menu

The FAB beside the floating bar, as tall as it (64dp). It opens its actions
above it, as Material's FAB menu does. Close it yourself when an action is
chosen; Android's back closes it too, before it leaves the page. It keeps Material's 16dp margins itself, so add none; in Flutter,
`M3EFabMenuLocation` lets it be a `Scaffold`'s floating action button.

<!-- snippet: kmp/expandable_fab -->
```kotlin
var fabOpen by remember { mutableStateOf(false) }
Box(Modifier.fillMaxSize()) {
    M3EExpandableFab(
        expanded = fabOpen,
        onToggle = { fabOpen = !fabOpen },
        actions = listOf(
            M3EFabAction("Expense", Icons.Rounded.ShoppingCart) {
                fabOpen = false
                addExpense()
            },
            M3EFabAction("Income", Icons.Rounded.Savings) {
                fabOpen = false
                addIncome()
            },
        ),
        modifier = Modifier
            .align(Alignment.BottomEnd)
            .navigationBarsPadding(), // it keeps Material's FAB margins itself
    )
}
```

<!-- snippet: flutter/floating_fab_menu -->
```dart
bool fabOpen = false;

@override
Widget build(BuildContext context) {
  return Scaffold(
    // Adds no margin: the menu keeps Material's own.
    floatingActionButtonLocation: const M3EFabMenuLocation(),
    floatingActionButton: M3EExpandableFab(
      expanded: fabOpen,
      onToggle: () => setState(() => fabOpen = !fabOpen),
      actions: [
        M3EFabAction(
          label: 'Expense',
          icon: Icons.shopping_cart_rounded,
          onTap: () {
            setState(() => fabOpen = false);
            widget.addExpense();
          },
        ),
        M3EFabAction(
          label: 'Income',
          icon: Icons.savings_rounded,
          onTap: () {
            setState(() => fabOpen = false);
            widget.addIncome();
          },
        ),
      ],
    ),
  );
}
```

In SwiftUI its actions open in a menu that grows out of the button, as
iOS's buttons with several actions do. The menu keeps its own open state,
so there is nothing to bind, and picking an action closes it.

<!-- snippet: swift/expandable_fab -->
```swift
Text("Entries")
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .overlay(alignment: .bottomTrailing) {
        // Its actions open in a menu; it keeps its own 16-point margins.
        M3EExpandableFab(actions: [
            M3EFabAction("Expense", systemImage: "cart", action: addExpense),
            M3EFabAction("Income", systemImage: "banknote", action: addIncome),
        ])
    }
```

The Flutter kit's menu is built from ports of Compose's
`FloatingActionButtonMenu`, `FloatingActionButtonMenuItem` and
`ToggleFloatingActionButton` (`M3EFabMenu`, `M3EFabMenuItem`,
`M3EToggleFab`), which can be used on their own.

### Floating toolbar

A 64 high pill of actions that floats over the content, in standard
(`surfaceContainer`) or vibrant (`primaryContainer`) colours. While
expanded, optional leading and trailing groups spring open beside the main
actions. With its exit-always scroll behaviour it slides off screen as the
content is pulled up, returns as it is pulled down, settles fully shown or
hidden when the scroll ends, and can be dragged. In Flutter, pass the
behaviour's `handleScrollNotification` to a `NotificationListener` around
the scrolling content (Compose's `nestedScroll`).

<!-- snippet: kmp/floating_toolbar -->
```kotlin
// Hides the toolbar as the list is pulled up, shows it as it is pulled
// down.
val scrollBehavior = FloatingToolbarDefaults.exitAlwaysScrollBehavior(
    exitDirection = FloatingToolbarExitDirection.Bottom,
)
Box(Modifier.fillMaxSize().nestedScroll(scrollBehavior)) {
    LazyColumn {
        items(50) { index ->
            ListItem { Text("Paragraph ${index + 1}") }
        }
    }
    HorizontalFloatingToolbar(
        expanded = true,
        modifier = Modifier
            .align(Alignment.BottomCenter)
            .offset(y = -FloatingToolbarDefaults.ScreenOffset),
        scrollBehavior = scrollBehavior,
        leadingContent = {
            IconButton(onClick = onUndo) {
                Icon(Icons.AutoMirrored.Filled.Undo, contentDescription = "Undo")
            }
        },
    ) {
        IconButton(onClick = onFormat) {
            Icon(Icons.Filled.FormatBold, contentDescription = "Bold")
        }
        IconButton(onClick = onShare) {
            Icon(Icons.Filled.Share, contentDescription = "Share")
        }
    }
}
```

<!-- snippet: flutter/floating_toolbar -->
```dart
// Hides the toolbar as the list is pulled up, shows it as it is pulled
// down.
final scrollBehavior = M3EFloatingToolbarScrollBehavior.exitAlways(
  exitDirection: M3EFloatingToolbarExitDirection.bottom,
);

@override
void dispose() {
  scrollBehavior.dispose();
  super.dispose();
}

@override
Widget build(BuildContext context) {
  return Stack(
    children: [
      NotificationListener<ScrollNotification>(
        onNotification: scrollBehavior.handleScrollNotification,
        child: ListView.builder(
          itemCount: 50,
          itemBuilder: (context, index) =>
              ListTile(title: Text('Paragraph ${index + 1}')),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(
            M3EFloatingToolbarDefaults.screenOffset,
          ),
          child: M3EHorizontalFloatingToolbar(
            expanded: true,
            scrollBehavior: scrollBehavior,
            leadingChildren: [
              IconButton(
                onPressed: widget.onUndo,
                icon: const Icon(Icons.undo),
                tooltip: 'Undo',
              ),
            ],
            children: [
              IconButton(
                onPressed: widget.onFormat,
                icon: const Icon(Icons.format_bold),
                tooltip: 'Bold',
              ),
              IconButton(
                onPressed: widget.onShare,
                icon: const Icon(Icons.share),
                tooltip: 'Share',
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
```

With a floating action button beside it, collapsing shrinks the toolbar
into the button, which grows from 56 to 80. The vertical nested scroll
collapses it after 40 of scrolling down and expands it after 40 back (in
Compose a modifier, imported from `FloatingToolbarDefaults`; in Flutter a
widget around the list).
Screen reader users get actions to expand and collapse it, and while touch
exploration is on it stays expanded.

<!-- snippet: kmp/floating_toolbar_fab -->
```kotlin
var expanded by rememberSaveable { mutableStateOf(true) }
Box(Modifier.fillMaxSize()) {
    // Collapses the toolbar into its button as the list scrolls down,
    // and expands it again as the list scrolls back.
    LazyColumn(
        Modifier.floatingToolbarVerticalNestedScroll(
            expanded = expanded,
            onExpand = { expanded = true },
            onCollapse = { expanded = false },
        ),
    ) {
        items(50) { index ->
            ListItem { Text("Message ${index + 1}") }
        }
    }
    HorizontalFloatingToolbar(
        expanded = expanded,
        floatingActionButton = {
            FloatingToolbarDefaults.VibrantFloatingActionButton(onClick = onCompose) {
                Icon(Icons.Filled.Edit, contentDescription = "Compose")
            }
        },
        modifier = Modifier
            .align(Alignment.BottomEnd)
            .offset(
                x = -FloatingToolbarDefaults.ScreenOffset,
                y = -FloatingToolbarDefaults.ScreenOffset,
            ),
        colors = FloatingToolbarDefaults.vibrantFloatingToolbarColors(),
    ) {
        IconButton(onClick = onArchive) {
            Icon(Icons.Outlined.Archive, contentDescription = "Archive")
        }
        IconButton(onClick = {}) {
            Icon(Icons.AutoMirrored.Outlined.Label, contentDescription = "Label")
        }
    }
}
```

<!-- snippet: flutter/floating_toolbar_fab -->
```dart
bool expanded = true;

@override
Widget build(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return Stack(
    children: [
      // Collapses the toolbar into its button as the list scrolls down,
      // and expands it again as the list scrolls back.
      M3EFloatingToolbarVerticalNestedScroll(
        expanded: expanded,
        onExpand: () => setState(() => expanded = true),
        onCollapse: () => setState(() => expanded = false),
        child: ListView.builder(
          itemCount: 50,
          itemBuilder: (context, index) =>
              ListTile(title: Text('Message ${index + 1}')),
        ),
      ),
      Align(
        alignment: AlignmentDirectional.bottomEnd,
        child: Padding(
          padding: const EdgeInsets.all(
            M3EFloatingToolbarDefaults.screenOffset,
          ),
          child: M3EHorizontalFloatingToolbar.withFab(
            expanded: expanded,
            colors: M3EFloatingToolbarDefaults.vibrantFloatingToolbarColors(
              scheme,
            ),
            floatingActionButton: M3EFloatingToolbarFab.vibrant(
              onPressed: widget.onCompose,
              semanticLabel: 'Compose',
              child: const Icon(Icons.edit),
            ),
            children: [
              IconButton(
                onPressed: widget.onArchive,
                icon: const Icon(Icons.archive_outlined),
                tooltip: 'Archive',
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.label_outline),
                tooltip: 'Label',
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
```

### App bars

`M3EShellAppBar` is a top-level page's: a flat bar with the title at the
start in `pageTitle`. `M3ESecondaryAppBar` is a page further in: a centred
title and a filled tonal back button, whose round corners squeeze in to 8dp
while it is pressed (`IconButtonDefaults.shapes()`).

<!-- snippet: kmp/app_bars -->
```kotlin
Scaffold(
    topBar = {
        M3ESecondaryAppBar(
            title = "Groceries",
            onBackClick = onBack,
            actions = {
                IconButton(onClick = onEdit) {
                    Icon(Icons.Rounded.Edit, contentDescription = "Edit")
                }
            },
        )
    },
) { padding ->
    Text("12 entries", Modifier.padding(padding))
}
```

<!-- snippet: flutter/app_bars -->
```dart
return Scaffold(
  appBar: M3ESecondaryAppBar(
    title: 'Groceries',
    // onBack defaults to Navigator.maybePop
    actions: [
      IconButton(
        onPressed: edit,
        icon: const Icon(Icons.edit_rounded),
        tooltip: 'Edit',
      ),
    ],
  ),
  body: const Text('12 entries'),
);
```

In SwiftUI they are modifiers on a page of a `NavigationStack`, for its
navigation bar. `m3eShellAppBar` gives it a large title that shrinks into
the bar as the page scrolls; `m3eSecondaryAppBar` an inline title and the
system's back button, which goes back by itself and lets the page be
swiped away from the leading edge. Pass `onBack` for the kit's own back
chevron instead, for a page that must confirm before it is left.

<!-- snippet: swift/app_bars -->
```swift
// A page pushed onto a NavigationStack: the system's back button goes back.
Text("12 entries")
    .m3eSecondaryAppBar("Groceries") {
        Button("Edit", systemImage: "pencil", action: edit)
    }
```

The back button's name for assistive tech is `backContentDescription` in
Compose, which says "Back", or "返回" in Chinese, unless you pass the app's
own translation, `backSemanticLabel` in Flutter, which defaults to
Material's localized back label, and `backLabel` in SwiftUI, for the kit's
own chevron, which says "Back" or "返回". The kit's other built-in labels
work the same way in the three kits: English, or Chinese (simplified or
traditional) in a Chinese locale, until you pass your own.

### Material's app bars

Material's own Expressive top app bars, besides the kit's two above. The
small one is a 64 high row with an optional subtitle under the title;
`titleHorizontalAlignment` places both at the start, centre or end
(centred on the whole bar for as long as they clear the icon and the
actions). It turns `surfaceContainer` while the page scrolls under it: in
Compose with a scroll behaviour, in Flutter with
`notificationPredicate`.

<!-- snippet: kmp/top_app_bar_subtitle -->
```kotlin
// Turns surfaceContainer when the list scrolls under it.
val scrollBehavior = TopAppBarDefaults.pinnedScrollBehavior()
Scaffold(
    modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
    topBar = {
        TopAppBar(
            title = { Text("Inbox") },
            subtitle = { Text("3 unread") },
            titleHorizontalAlignment = Alignment.CenterHorizontally,
            navigationIcon = {
                IconButton(onClick = onBack) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                }
            },
            actions = {
                IconButton(onClick = onSearch) {
                    Icon(Icons.Filled.Search, contentDescription = "Search")
                }
            },
            scrollBehavior = scrollBehavior,
        )
    },
) { padding ->
    LazyColumn(contentPadding = padding) {
        items(30) { index ->
            ListItem { Text("Message ${index + 1}") }
        }
    }
}
```

<!-- snippet: flutter/top_app_bar_subtitle -->
```dart
return Scaffold(
  appBar: M3ETopAppBar(
    title: const Text('Inbox'),
    subtitle: const Text('3 unread'),
    titleHorizontalAlignment: CrossAxisAlignment.center,
    navigationIcon: IconButton(
      onPressed: onBack,
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back),
    ),
    actions: [
      IconButton(
        onPressed: onSearch,
        tooltip: 'Search',
        icon: const Icon(Icons.search),
      ),
    ],
    // Turns surfaceContainer when the list scrolls under it.
    notificationPredicate: defaultScrollNotificationPredicate,
  ),
  body: ListView.builder(
    itemCount: 30,
    itemBuilder: (context, index) =>
        ListTile(title: Text('Message ${index + 1}')),
  ),
);
```

The medium and large flexible bars collapse as the page scrolls: from 112
(136 with a subtitle) or 120 (152) down to 64. The big title shrinks away
while a small copy fades into the top row, and the bar turns
`surfaceContainer`; a scroll that stops part way springs it open or shut,
whichever is nearer. In Compose they take a scroll behaviour and the
page's `nestedScroll`; in Flutter they are slivers, first in a
`CustomScrollView`, and take the behaviour by name
(`exitUntilCollapsed`, `enterAlways` or `pinned`).

<!-- snippet: kmp/medium_flexible_top_app_bar -->
```kotlin
val scrollBehavior = TopAppBarDefaults.exitUntilCollapsedScrollBehavior()
Scaffold(
    modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
    topBar = {
        // 136dp with its subtitle, collapsing to 64dp as the list scrolls.
        MediumFlexibleTopAppBar(
            title = { Text("Inbox") },
            subtitle = { Text("3 unread") },
            navigationIcon = {
                IconButton(onClick = onBack) {
                    Icon(Icons.AutoMirrored.Filled.ArrowBack, contentDescription = "Back")
                }
            },
            scrollBehavior = scrollBehavior,
        )
    },
) { padding ->
    LazyColumn(contentPadding = padding) {
        items(30) { index ->
            ListItem { Text("Message ${index + 1}") }
        }
    }
}
```

<!-- snippet: flutter/medium_flexible_top_app_bar -->
```dart
return Scaffold(
  body: CustomScrollView(
    slivers: [
      // 136dp with its subtitle, collapsing to 64dp as the list scrolls.
      M3EMediumFlexibleTopAppBar(
        title: const Text('Inbox'),
        subtitle: const Text('3 unread'),
        navigationIcon: IconButton(
          onPressed: onBack,
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      SliverList.builder(
        itemCount: 30,
        itemBuilder: (context, index) =>
            ListTile(title: Text('Message ${index + 1}')),
      ),
    ],
  ),
);
```

<!-- snippet: kmp/large_flexible_top_app_bar -->
```kotlin
// Collapses as the page scrolls up, and comes back as soon as it
// scrolls down.
val scrollBehavior = TopAppBarDefaults.enterAlwaysScrollBehavior()
Scaffold(
    modifier = Modifier.nestedScroll(scrollBehavior.nestedScrollConnection),
    topBar = {
        LargeFlexibleTopAppBar(
            title = { Text("Photos") },
            subtitle = { Text("Shared with you") },
            titleHorizontalAlignment = Alignment.CenterHorizontally,
            scrollBehavior = scrollBehavior,
        )
    },
) { padding ->
    Column(Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState())) {
        Spacer(Modifier.height(2000.dp))
    }
}
```

<!-- snippet: flutter/large_flexible_top_app_bar -->
```dart
return const Scaffold(
  body: CustomScrollView(
    slivers: [
      // Collapses as the list scrolls up, and comes back as soon as it
      // scrolls down.
      M3ELargeFlexibleTopAppBar(
        title: Text('Photos'),
        subtitle: Text('Shared with you'),
        titleHorizontalAlignment: CrossAxisAlignment.center,
        scrollBehavior: M3ETopAppBarScrollBehavior.enterAlways,
      ),
      SliverFillRemaining(
        hasScrollBody: false,
        child: SizedBox(height: 2000),
      ),
    ],
  ),
);
```

An app bar row lays out the bar's actions from the start for as long as
they fit, and puts the rest in a menu behind a "More options" button;
`maxItemCount` caps the actions shown, the button included. Each item's
label is its tooltip and its menu text.

<!-- snippet: kmp/app_bar_row -->
```kotlin
var starred by remember { mutableStateOf(false) }
Scaffold(
    topBar = {
        TopAppBar(
            title = { Text("Note") },
            actions = {
                // Two items and the overflow indicator: Share and Delete go
                // into its menu.
                AppBarRow(maxItemCount = 3) {
                    clickableItem(
                        onClick = onEdit,
                        icon = { Icon(Icons.Filled.Edit, contentDescription = "Edit") },
                        label = "Edit",
                    )
                    toggleableItem(
                        checked = starred,
                        onCheckedChange = { starred = it },
                        icon = {
                            Icon(
                                if (starred) Icons.Filled.Star else Icons.Filled.StarBorder,
                                contentDescription = "Star",
                            )
                        },
                        label = "Star",
                    )
                    clickableItem(
                        onClick = onShare,
                        icon = { Icon(Icons.Filled.Share, contentDescription = "Share") },
                        label = "Share",
                    )
                    clickableItem(
                        onClick = onDelete,
                        icon = { Icon(Icons.Filled.Delete, contentDescription = "Delete") },
                        label = "Delete",
                    )
                }
            },
        )
    },
) {}
```

<!-- snippet: flutter/app_bar_row -->
```dart
bool starred = false;

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: M3ETopAppBar(
      title: const Text('Note'),
      actions: [
        // Two items and the overflow indicator: Share and Delete go
        // into its menu.
        M3EAppBarRow(
          maxItemCount: 3,
          items: [
            M3EAppBarItem.clickable(
              onPressed: widget.onEdit,
              icon: const Icon(Icons.edit),
              label: 'Edit',
            ),
            M3EAppBarItem.toggleable(
              selected: starred,
              onChanged: (value) => setState(() => starred = value),
              icon: Icon(starred ? Icons.star : Icons.star_border),
              label: 'Star',
            ),
            M3EAppBarItem.clickable(
              onPressed: widget.onShare,
              icon: const Icon(Icons.share),
              label: 'Share',
            ),
            M3EAppBarItem.clickable(
              onPressed: widget.onDelete,
              icon: const Icon(Icons.delete),
              label: 'Delete',
            ),
          ],
        ),
      ],
    ),
  );
}
```

The column is the same, top to bottom, for a vertical toolbar: give it a
height.

<!-- snippet: kmp/app_bar_column -->
```kotlin
// What does not fit in 120dp goes into the overflow menu.
AppBarColumn(Modifier.height(120.dp)) {
    clickableItem(
        onClick = onZoomIn,
        icon = { Icon(Icons.Filled.ZoomIn, contentDescription = "Zoom in") },
        label = "Zoom in",
    )
    clickableItem(
        onClick = onZoomOut,
        icon = { Icon(Icons.Filled.ZoomOut, contentDescription = "Zoom out") },
        label = "Zoom out",
    )
    clickableItem(
        onClick = onLayers,
        icon = { Icon(Icons.Filled.Layers, contentDescription = "Layers") },
        label = "Layers",
    )
}
```

<!-- snippet: flutter/app_bar_column -->
```dart
// What does not fit in 120dp goes into the overflow menu.
return SizedBox(
  height: 120,
  child: M3EAppBarColumn(
    items: [
      M3EAppBarItem.clickable(
        onPressed: onZoomIn,
        icon: const Icon(Icons.zoom_in),
        label: 'Zoom in',
      ),
      M3EAppBarItem.clickable(
        onPressed: onZoomOut,
        icon: const Icon(Icons.zoom_out),
        label: 'Zoom out',
      ),
      M3EAppBarItem.clickable(
        onPressed: onLayers,
        icon: const Icon(Icons.layers),
        label: 'Layers',
      ),
    ],
  ),
);
```

## Dialogs, sheets and messages

### Confirm dialog

Asks before an action: an optional icon badge, a title, a message and two
full-pill buttons, which squeeze to 8dp corners while pressed
(`ButtonDefaults.shapes()`). `isDestructive` colours the confirm button as an error.
Pass `null` as the cancel label for a single button.

In Compose it is a composable you show while a flag is set, and both
callbacks must clear it. In Flutter it is a function that shows the dialog
and returns whether the user confirmed.

In SwiftUI it is a modifier that shows iOS's own alert while a binding is
true; either button closes it by itself. An alert has no icon, so there is
none. For a single button pass `showsCancelButton: false`, except in a
destructive alert: an alert does not close on a tap outside it, so a
destructive one always keeps its cancel button.

<!-- snippet: kmp/confirm_dialog -->
```kotlin
var asking by remember { mutableStateOf(false) }
TextButton(onClick = { asking = true }) { Text("Delete entry") }
if (asking) {
    M3EConfirmDialog(
        title = "Delete this entry?",
        message = "It cannot be restored.",
        confirmLabel = "Delete",
        onConfirm = {
            asking = false
            delete()
        },
        onDismiss = { asking = false },
        icon = Icons.Rounded.Delete,
        isDestructive = true,
    )
}
```

<!-- snippet: flutter/confirm_dialog -->
```dart
Future<void> confirmDelete(BuildContext context, VoidCallback delete) async {
  final confirmed = await showM3EConfirmDialog(
    context,
    title: 'Delete this entry?',
    message: 'It cannot be restored.',
    cancelLabel: 'Cancel',
    confirmLabel: 'Delete',
    icon: Icons.delete_rounded,
    isDestructive: true,
  );
  if (confirmed) delete();
}
```

<!-- snippet: swift/confirm_dialog -->
```swift
@State private var isAsking = false

var body: some View {
    Button("Delete entry") { isAsking = true }
        .m3eConfirmDialog(
            "Delete this entry?",
            isPresented: $isAsking,
            confirmTitle: "Delete",
            isDestructive: true
        ) {
            delete()
        } message: {
            Text("It cannot be restored.")
        }
}
```

### Bottom sheet

Material's modal bottom sheet with the kit's look: 28dp top corners, a drag
handle, a title (and optional subtitle), and padding for the keyboard and
the navigation bar. It opens fully expanded. In Compose it is a composable
you show while a flag is set; in Flutter, `showM3EBottomSheet` shows it and
returns what the sheet is popped with, or null when it is dismissed. Its
title is a heading. Flutter's opens on the root navigator, over a shell's
navigation bar as Compose's window does, unless `useRootNavigator` is
false. In
SwiftUI, `m3eBottomSheet` is a modifier that presents it while a binding
is true: it opens to its content's height, with no half-way stop, and
closes with a swipe down or a tap outside.

<!-- snippet: kmp/bottom_sheet -->
```kotlin
var sorting by remember { mutableStateOf(false) }
TextButton(onClick = { sorting = true }) { Text("Sort") }
if (sorting) {
    M3EBottomSheet(
        title = "Sort by",
        onDismissRequest = { sorting = false },
    ) {
        M3ESettingRow(title = "Date", onClick = { sorting = false }, showChevron = false)
        M3ESettingRow(title = "Amount", onClick = { sorting = false }, showChevron = false)
    }
}
```

<!-- snippet: flutter/bottom_sheet -->
```dart
Future<void> chooseSort(
  BuildContext context,
  ValueChanged<String> sortBy,
) async {
  final sort = await showM3EBottomSheet<String>(
    context,
    title: 'Sort by',
    builder: (context) => Column(
      children: [
        M3ESettingRow(
          title: 'Date',
          onTap: () => Navigator.pop(context, 'date'),
          showChevron: false,
        ),
        M3ESettingRow(
          title: 'Amount',
          onTap: () => Navigator.pop(context, 'amount'),
          showChevron: false,
        ),
      ],
    ),
  );
  if (sort != null) sortBy(sort); // null: dismissed
}
```

<!-- snippet: swift/bottom_sheet -->
```swift
@State private var isSorting = false

var body: some View {
    Button("Sort") { isSorting = true }
        .m3eBottomSheet("Sort by", isPresented: $isSorting) {
            M3ESegmentedCardList {
                M3ESettingRow("Date", showsChevron: false) { isSorting = false }
                M3ESettingRow("Amount", showsChevron: false) { isSorting = false }
            }
        }
}
```

### Bottom sheet that stays

A page whose sheet stays at the bottom edge: a player over a library, or
results over a map. It peeks out, and is dragged, or its handle tapped, to
show all of it, while the page behind stays in use. A list in the sheet
scrolls once the sheet is expanded, and drags it down from its top.

In Compose it is Material's own `BottomSheetScaffold`; the Flutter kit has a
port, `M3EBottomSheetScaffold`. Give its list the controller it hands you,
and move it through its state's `expand()`, `partialExpand()`, `show()` and
`hide()`. A sheet can be put away only if `hidden` is among its
`enabledValues`. Its snack bars show above the peeking sheet, from
`showM3ESnackBar` with a context inside it. Flutter's stops below the status
bar, where Compose's goes under it.

The peek is measured from the window's edge, so add the navigation bar's
height. The page is given that much padding at the bottom, in Flutter as
`MediaQuery`'s, which a `ListView` keeps clear by itself.

<!-- snippet: kmp/bottom_sheet_scaffold -->
```kotlin
val state = rememberBottomSheetScaffoldState()
val scope = rememberCoroutineScope()
val navigationBar = WindowInsets.navigationBars.asPaddingValues().calculateBottomPadding()
BottomSheetScaffold(
    sheetContent = {
        LazyColumn { // the list drags the sheet too
            items(tracks) { ListItem(Modifier.fillMaxWidth()) { Text(it) } }
        }
    },
    scaffoldState = state,
    // The handle's 48 and a line, clear of the navigation bar.
    sheetPeekHeight = 96.dp + navigationBar,
) { padding ->
    Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
        Button(onClick = { scope.launch { state.bottomSheetState.expand() } }) {
            Text("Show the queue")
        }
    }
}
```

<!-- snippet: flutter/bottom_sheet_scaffold -->
```dart
final scaffold = GlobalKey<M3EBottomSheetScaffoldState>();

@override
Widget build(BuildContext context) {
  return M3EBottomSheetScaffold(
    key: scaffold,
    // The handle's 48 and a line, clear of the navigation bar.
    peekHeight: 96 + MediaQuery.viewPaddingOf(context).bottom,
    sheetBuilder: (context, scrollController) => ListView(
      controller: scrollController, // the list drags the sheet too
      children: [
        for (final track in tracks) M3EListItem(content: Text(track)),
      ],
    ),
    body: Center(
      child: FilledButton(
        onPressed: () => scaffold.currentState?.expand(),
        child: const Text('Show the queue'),
      ),
    ),
  );
}
```

In SwiftUI use a `sheet` with `presentationDetents` and
`presentationBackgroundInteraction`.

### Option sheet

A bottom sheet to choose one of a list from, in place of a dropdown. The
options are segmented list items, each with an optional line under it and
an icon; the selected one has a check mark. Choosing plays a selection
haptic and closes the sheet, also for the option already selected. A long
list scrolls, and in Compose and Flutter opens at the selected option. In
SwiftUI the options are rows on one card, with iOS's checkmark in the tint.

<!-- snippet: kmp/option_sheet -->
```kotlin
var order by remember { mutableStateOf("Date") }
var choosing by remember { mutableStateOf(false) }
TextButton(onClick = { choosing = true }) { Text("Sort by $order") }
if (choosing) {
    M3EOptionSheet(
        title = "Sort by",
        items = listOf("Date", "Amount", "Category"),
        selected = order,
        labelOf = { it },
        onSelect = { order = it },
        onDismissRequest = { choosing = false }, // also after a choice
    )
}
```

<!-- snippet: flutter/option_sheet -->
```dart
String order = 'Date';

Future<void> chooseOrder() async {
  final chosen = await showM3EOptionSheet<String>(
    context,
    title: 'Sort by',
    items: const ['Date', 'Amount', 'Category'],
    selectedValue: order,
    labelBuilder: (item) => item,
  );
  if (chosen != null) setState(() => order = chosen); // null: dismissed
}

@override
Widget build(BuildContext context) {
  return TextButton(onPressed: chooseOrder, child: Text('Sort by $order'));
}
```

<!-- snippet: swift/option_sheet -->
```swift
private let orders = ["Date", "Amount", "Category"]
@State private var order = "Date"
@State private var isChoosing = false

var body: some View {
    Button("Sort by \(order)") { isChoosing = true }
        .m3eOptionSheet("Sort by", isPresented: $isChoosing, items: orders, selection: $order) {
            Text($0)
        }
}
```

### Floating snack bar

A floating message pill with an optional icon and action. Screen readers
announce it when it appears. It sits 96dp up by default (`bottomClearance`)
to clear the floating navigation bar. In Compose and Flutter it does not
hide by itself: remove it when its time is up, its action runs, or
`onDismiss` is called, or let a [snack bar host](#snack-bar-host) do so.
Place it
at the bottom of a `Box` (Compose) or `Stack` (Flutter). It is drawn over
whatever is under it, a floating action button too: unlike Material's
`Scaffold`, it does not move the button up, so an app with both keeps them
apart itself, or accepts the overlap while the message shows.

<!-- snippet: kmp/floating_snack_bar -->
```kotlin
var saved by remember { mutableStateOf(true) }
Box(Modifier.fillMaxSize()) {
    if (saved) {
        M3EFloatingSnackBar(
            message = "Entry saved",
            modifier = Modifier.align(Alignment.BottomCenter),
            icon = Icons.Rounded.CheckCircle,
            actionLabel = "Undo",
            onAction = {
                saved = false
                undo()
            },
            onDismiss = { saved = false },
        )
    }
}
```

<!-- snippet: flutter/floating_snack_bar -->
```dart
bool saved = true;

@override
Widget build(BuildContext context) {
  return Stack(
    fit: StackFit.expand,
    children: [
      if (saved)
        Align(
          alignment: Alignment.bottomCenter,
          child: M3EFloatingSnackBar(
            message: 'Entry saved',
            icon: Icons.check_circle_rounded,
            actionLabel: 'Undo',
            onAction: () {
              setState(() => saved = false);
              widget.undo();
            },
            onDismiss: () => setState(() => saved = false),
          ),
        ),
    ],
  );
}
```

In SwiftUI it is a modifier: a Liquid Glass capsule over the bottom of the
view it is on, above the bottom safe area. It leaves by itself after
`duration` (4 seconds by default, or nil to stay), though while VoiceOver
runs one with an action stays until it is closed. Put it on a tab's
content, inside the tab bar: the safe area then takes in the bar, so it
floats above it, 16 points up (`bottomClearance`).

<!-- snippet: swift/floating_snack_bar -->
```swift
@State private var isSaved = true

var body: some View {
    Text("Entries")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Leaves by itself after 4 seconds, or as Undo is tapped.
        .m3eFloatingSnackBar(
            isPresented: $isSaved,
            message: "Entry saved",
            systemImage: "checkmark.circle.fill",
            actionLabel: Text("Undo"),
            action: undo
        )
}
```

### Snack bar host

Shows floating snack bars for you, one at a time: `showM3ESnackBar` shows
or queues one, and tells whether its action was pressed or it was
dismissed. As in Material, one without an action leaves after 4 seconds,
and one with an action stays until it is pressed or dismissed, unless you
give a duration. It fades in as it grows, and sits above the navigation bar
or the keyboard.

In Compose the host is Material's `SnackbarHost` drawing the kit's snack
bar, over a `SnackbarHostState`:

<!-- snippet: kmp/snack_bar_host -->
```kotlin
val snackBars = remember { SnackbarHostState() }
val scope = rememberCoroutineScope()
Box(Modifier.fillMaxSize()) {
    TextButton(
        onClick = {
            scope.launch {
                val result = snackBars.showM3ESnackBar(
                    message = "Entry deleted",
                    icon = Icons.Rounded.CheckCircle,
                    actionLabel = "Undo",
                    duration = SnackbarDuration.Long,
                )
                if (result == SnackbarResult.ActionPerformed) restore()
            }
        },
    ) {
        Text("Delete")
    }
    M3ESnackBarHost(snackBars, Modifier.align(Alignment.BottomCenter))
}
```

In Flutter the host wraps the page or the whole app, and any context under
it can show one:

<!-- snippet: flutter/snack_bar_host -->
```dart
class HostedApp extends StatelessWidget {
  const HostedApp({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: M3ETheme.light(),
      // One host for the whole app: snack bars stay while pages change.
      builder: (context, child) => M3ESnackBarHost(child: child!),
      home: home,
    );
  }
}

Future<void> deleteEntry(BuildContext context, VoidCallback restore) async {
  final result = await showM3ESnackBar(
    context,
    message: 'Entry deleted',
    icon: Icons.delete_rounded,
    actionLabel: 'Undo',
    duration: const Duration(seconds: 10),
  );
  if (result == M3ESnackBarResult.actionPerformed) restore();
}
```

In SwiftUI, `m3eFloatingSnackBar` above times itself.

### Rich tooltip

A small card that explains the thing it is beside, with a title and an
action if you like. It shows on a long press or under a mouse, and goes
after a moment; a persistent one stays until a tap elsewhere. For a name
alone, use the plain tooltip, Compose's `PlainTooltip` or Flutter's
`Tooltip`, which has its look in the kit's theme.

<!-- snippet: kmp/rich_tooltip -->
```kotlin
val state = rememberTooltipState(isPersistent = true) // time to reach the action
val scope = rememberCoroutineScope()
TooltipBox(
    positionProvider = TooltipDefaults.rememberTooltipPositionProvider(TooltipAnchorPosition.Above),
    tooltip = {
        RichTooltip(
            title = { Text("Budget left") },
            action = {
                TextButton(
                    onClick = {
                        state.dismiss()
                        onLearnMore()
                    },
                ) {
                    Text("Learn more")
                }
            },
        ) {
            Text("What is left of this month's budget.")
        }
    },
    state = state,
    hasAction = true,
) {
    // A tap shows it too, not only a long press.
    IconButton(onClick = { scope.launch { state.show() } }) {
        Icon(Icons.Rounded.Info, contentDescription = "About")
    }
}
```

<!-- snippet: flutter/rich_tooltip -->
```dart
final tooltip = GlobalKey<M3ERichTooltipState>();

@override
Widget build(BuildContext context) {
  return M3ERichTooltip(
    key: tooltip,
    title: const Text('Budget left'),
    text: const Text("What is left of this month's budget."),
    action: TextButton(
      onPressed: () {
        tooltip.currentState?.hide();
        widget.onLearnMore();
      },
      child: const Text('Learn more'),
    ),
    persistent: true, // time to reach the action
    child: IconButton(
      // A tap shows it too, not only a long press.
      onPressed: () => tooltip.currentState?.show(),
      icon: const Icon(Icons.info_outline_rounded, semanticLabel: 'About'),
    ),
  );
}
```

In SwiftUI use a `popover`.

## Empty, error and loading states

### Empty state

A card for a list with nothing in it yet, with an optional action. Its
action button, like the error state's retry button, plays a light haptic,
and squeezes to 8dp corners while pressed (`ButtonDefaults.shapes()`).

<!-- snippet: kmp/empty_state -->
```kotlin
M3EEmptyStateCard(
    title = "No entries yet",
    subtitle = "Add your first expense to see it here.",
    actionLabel = "Add expense",
    onAction = addEntry,
)
```

<!-- snippet: flutter/empty_state -->
```dart
return M3EEmptyStateCard(
  title: 'No entries yet',
  subtitle: 'Add your first expense to see it here.',
  actionLabel: 'Add expense',
  onAction: addEntry,
);
```

In SwiftUI it takes the layout of iOS's `ContentUnavailableView`, in a card
washed with the tint: a large SF Symbol in the tint (a tray by default),
the title, the description and the action, centred.

<!-- snippet: swift/empty_state -->
```swift
M3EEmptyStateCard(
    "No entries yet",
    description: Text("Add your first expense to see it here."),
    actionTitle: "Add expense",
    action: addEntry
)
```

### Error state

A card for content that failed to load, with a retry button.
`M3EErrorStateCard` stands for a whole page, and `M3EInlineErrorCard` for one
section of a page that did load: a message on a light `errorContainer` wash
with a tonal retry button. Both retry labels default to the kit's
translated "Retry". The page card's button takes an icon too (Compose and
Flutter `retryIcon`, SwiftUI `retrySystemImage`).

<!-- snippet: kmp/error_state -->
```kotlin
M3EErrorStateCard(
    title = "Couldn't load your entries",
    message = "Check your connection and try again.",
    onRetry = reload,
)
```

<!-- snippet: kmp/inline_error_card -->
```kotlin
// One section of a page that did load:
M3EInlineErrorCard(
    message = "Couldn't load this week's chart.",
    onRetry = reload,
    retryLabel = "Try again",
)
```

<!-- snippet: flutter/error_state -->
```dart
return Column(
  children: [
    // A whole page that failed to load:
    M3EErrorStateCard(
      title: "Couldn't load your entries",
      message: 'Check your connection and try again.',
      onRetry: reload,
    ),
    // One section of a page that did load:
    M3EInlineErrorCard(
      message: "Couldn't load this week's chart.",
      retryLabel: 'Try again',
      onRetry: reload,
    ),
  ],
);
```

In SwiftUI both show a warning symbol in iOS's red, and the inline card is
washed with iOS's red (`negativeWash`).

<!-- snippet: swift/error_state -->
```swift
M3EErrorStateCard(
    "Couldn't load your entries",
    description: Text("Check your connection and try again."),
    retryAction: reload
)
```

<!-- snippet: swift/inline_error_card -->
```swift
// One section of a page that did load:
M3EInlineErrorCard(
    "Couldn't load this week's chart.",
    retryTitle: "Try again",
    retryAction: reload
)
```

### Loading

`M3EPageSkeleton` is a placeholder for a whole page: a hero card, two tiles
and two list items, pulsing together. `M3EPulseBox` is one placeholder block
of your own size, for loading layouts of your own; in Flutter its parent
sets its width. The pulse stands still under reduced motion and in a hidden
tab. To screen readers the skeleton is one indeterminate progress
indicator that says "In progress" (进行中, 處理中), and its blocks are
skipped.

<!-- snippet: kmp/loading -->
```kotlin
if (loading) {
    M3EPageSkeleton() // a whole page's placeholder
} else {
    Text("Loaded")
}
M3EPulseBox(height = 72.dp, modifier = Modifier.fillMaxWidth()) // one placeholder block
```

<!-- snippet: flutter/loading -->
```dart
return loading
    ? const M3EPageSkeleton() // a whole page's placeholder
    : const Text('Loaded');
```

<!-- snippet: flutter/pulse_box -->
```dart
// One placeholder block; it takes its width from its parent.
return const SizedBox(width: double.infinity, child: M3EPulseBox(height: 72));
```

In SwiftUI VoiceOver reads it as an activity indicator; name the wait
yourself with `.accessibilityLabel(_:)`.

<!-- snippet: swift/loading -->
```swift
if isLoading {
    M3EPageSkeleton() // a whole page's placeholder
} else {
    Text("Loaded")
}
M3EPulseBox(height: 72) // one placeholder block, as wide as it is given
```

`M3EAppLoadingScreen` is a full-screen wait, such as a cold start: the app's
icon in a pulsing square over Material's loading indicator. The pulse stands
still under reduced motion, and in a hidden tab the indicator gives way to
an empty space of its size.

<!-- snippet: kmp/app_loading -->
```kotlin
M3EAppLoadingScreen(icon = Icons.Rounded.Wallet)
```

<!-- snippet: flutter/app_loading -->
```dart
return const M3EAppLoadingScreen(icon: Icons.wallet_rounded);
```

In SwiftUI the indicator is iOS's large activity indicator.

<!-- snippet: swift/app_loading -->
```swift
M3EAppLoadingScreen(systemImage: "wallet.bifold.fill")
```

### Pull to refresh

Pulling a list down past its top brings out an indicator, and letting go
once it is far enough refreshes. There are two: Compose's default, an arrow
that becomes a spinner, and the Expressive loading indicator, which takes
shape as it is pulled.

In Compose it is Material's own, and you say when the refresh is running;
the loading indicator is still experimental there. In the Flutter kit's port
the refresh is a `Future`, as with Flutter's `RefreshIndicator`, and
`M3EPullToRefreshBoxState.show` starts one without a pull.

<!-- snippet: kmp/pull_to_refresh -->
```kotlin
var refreshing by remember { mutableStateOf(false) }
val state = rememberPullToRefreshState()
val scope = rememberCoroutineScope()
PullToRefreshBox(
    isRefreshing = refreshing,
    onRefresh = {
        scope.launch {
            refreshing = true
            try {
                reload()
            } finally {
                refreshing = false
            }
        }
    },
    state = state,
    indicator = {
        // Leave this out for the arrow and spinner.
        PullToRefreshDefaults.LoadingIndicator(
            state = state,
            isRefreshing = refreshing,
            modifier = Modifier.align(Alignment.TopCenter),
        )
    },
) {
    LazyColumn(Modifier.fillMaxSize()) {
        items(entries) { entry -> ListItem { Text(entry) } }
    }
}
```

<!-- snippet: flutter/pull_to_refresh -->
```dart
return M3EPullToRefreshBox.loadingIndicator(
  onRefresh: reload, // the indicator stays until it completes
  child: ListView(
    // So that a short list can be pulled too.
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      for (final entry in entries) M3EListItem(content: Text(entry)),
    ],
  ),
);
```

In SwiftUI use iOS's `refreshable`.

### Staggered entrance

Lets the items of a list come in one after another: each fades in and
glides 12dp up on the theme's springs, 30ms after the one before (no later
than the ninth item).
It plays once, and does nothing under reduced motion. Items can be read and
tapped while they fade in.

<!-- snippet: kmp/staggered_entrance -->
```kotlin
val entries = listOf("Coffee", "Bus", "Lunch")
Column {
    entries.forEachIndexed { index, entry ->
        M3EStaggeredEntrance(index = index) {
            Text(entry, Modifier.padding(12.dp))
        }
    }
}
```

<!-- snippet: flutter/staggered_entrance -->
```dart
const entries = ['Coffee', 'Bus', 'Lunch'];
return Column(
  children: [
    for (final (index, entry) in entries.indexed)
      M3EStaggeredEntrance(
        index: index,
        child: Padding(padding: const EdgeInsets.all(12), child: Text(entry)),
      ),
  ],
);
```

<!-- snippet: swift/staggered_entrance -->
```swift
let entries = ["Coffee", "Bus", "Lunch"]
VStack(alignment: .leading) {
    ForEach(Array(entries.enumerated()), id: \.offset) { index, entry in
        M3EStaggeredEntrance(index: index) {
            Text(entry).padding(12)
        }
    }
}
```

## Figures and charts

### Currency text

Draws an amount the app has formatted. A two-digit fraction at the very end
(`.56`, `,00`) is dimmed, digits are tabular, and an amount too wide for its
space shrinks to fit rather than losing digits. Pass `dimCents = false`
(SwiftUI `dimsCents: false`) where the dimmed digits would be too faint.

<!-- snippet: kmp/currency_text -->
```kotlin
M3ECurrencyText(
    formatted = "$1,234.56", // the app formats; the kit draws it
    style = M3EThemeTokens.typography.heroMetric,
    color = MaterialTheme.colorScheme.onSurface,
)
```

<!-- snippet: flutter/currency_text -->
```dart
return M3ECurrencyText(
  formatted: r'$1,234.56', // the app formats; the kit draws it
  style: context.m3eTypography.heroMetric,
  color: Theme.of(context).colorScheme.onSurface,
);
```

In SwiftUI it can also format the amount itself, from a currency code, in
the environment's locale. It takes its font and colour from the
environment, as `Text` does, and its digits roll when it changes.

<!-- snippet: swift/currency_text -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    VStack(alignment: .leading) {
        M3ECurrencyText(formatted: "$1,234.56") // the app formats; the kit draws it
        M3ECurrencyText(1234.56, currencyCode: "USD") // or the kit formats it
    }
    .font(type.heroMetric)
}
```

### Progress

`M3EGappedLinearProgress` is Compose's Expressive linear indicator: a gap
between the filled part and the track, round ends and a stop dot. Changes
animate with Material's spring. `M3EAnimatedRingProgress` is a large ring
with content in the middle (Compose `centerContent`, Flutter `child`,
SwiftUI `center`), drawn as Compose's circular indicator, with a gap
between the filled arc and the track. Both spring to each new value, at
once under reduced motion, and screen readers hear them as progress bars.

<!-- snippet: kmp/progress -->
```kotlin
M3EGappedLinearProgress(progress = 0.62f, modifier = Modifier.fillMaxWidth())
M3EAnimatedRingProgress(progress = 0.62f) {
    Text("62%", style = M3EThemeTokens.typography.featuredMetric)
}
```

<!-- snippet: flutter/progress -->
```dart
return const M3EGappedLinearProgress(value: 0.62);
```

<!-- snippet: flutter/ring_progress -->
```dart
return M3EAnimatedRingProgress(
  value: 0.62,
  child: Text('62%', style: context.m3eTypography.featuredMetric),
);
```

In SwiftUI they are drawn as iOS draws a progress bar and ring: in the
tint, over a track of the tint at 20%, without the gap or the stop dot.
Change their colour with `.tint(_:)`, and name the bar for VoiceOver with
`.accessibilityLabel(_:)`.

<!-- snippet: swift/progress -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    VStack(spacing: 24) {
        M3EGappedLinearProgress(value: 0.62)
        M3EAnimatedRingProgress(value: 0.62) {
            Text(0.62, format: .percent).font(type.featuredMetric)
        }
    }
}
```

### Wavy progress

Material's Expressive progress indicators. The linear one is a line that
waves while the work is under way (flat up to 10% and from 95%), with a gap
to the track and a stop dot at its end; the circular one is a 48 ring
whose arc morphs into a wavy star. Without a value, two wavy lines chase
along the track, or a wavy arc spins, growing and shrinking. Like
Compose's, they do not animate a new value themselves: ease it as the
examples do. Under reduced motion the wave stops and the indeterminate
ones hold still. Screen readers hear a progress bar.

<!-- snippet: kmp/wavy_progress_linear -->
```kotlin
// downloaded: null until the size is known, then 0 to 1.
val label = Modifier.semantics { contentDescription = "Downloading" }
if (downloaded == null) {
    LinearWavyProgressIndicator(modifier = label)
} else {
    // The indicator jumps between values; ease each step.
    val progress by animateFloatAsState(
        targetValue = downloaded,
        animationSpec = WavyProgressIndicatorDefaults.ProgressAnimationSpec,
    )
    LinearWavyProgressIndicator(progress = { progress }, modifier = label)
}
```

<!-- snippet: flutter/wavy_progress_linear -->
```dart
// downloaded: null until the size is known, then 0 to 1.
if (downloaded == null) {
  return const M3ELinearWavyProgressIndicator.indeterminate(
    semanticLabel: 'Downloading',
  );
}
// Ease each step, as Compose's ProgressAnimationSpec does.
return TweenAnimationBuilder<double>(
  tween: Tween(end: downloaded),
  duration: m3eReducedMotionOf(context)
      ? Duration.zero
      : M3EWavyProgressIndicatorDefaults.progressAnimationDuration,
  builder: (context, value, _) => M3ELinearWavyProgressIndicator(
    value: value,
    semanticLabel: 'Downloading',
  ),
);
```

<!-- snippet: kmp/wavy_progress_circular -->
```kotlin
// synced: null while the count is unknown, then 0 to 1.
val label = Modifier.semantics { contentDescription = "Syncing" }
if (synced == null) {
    CircularWavyProgressIndicator(modifier = label)
} else {
    CircularWavyProgressIndicator(progress = { synced }, modifier = label)
}
```

<!-- snippet: flutter/wavy_progress_circular -->
```dart
// synced: null while the count is unknown, then 0 to 1.
return synced == null
    ? const M3ECircularWavyProgressIndicator.indeterminate(
        semanticLabel: 'Syncing',
      )
    : M3ECircularWavyProgressIndicator(
        value: synced,
        semanticLabel: 'Syncing',
      );
```

### Stat card

A tile for one figure: a label, the value, an icon badge in the colour of
its `tone` (`Primary`, `Positive` in `tertiary`, `Secondary`, or `Neutral`
in `onSurfaceVariant`, with no accent), and an optional trend pill, red
with `isNegativeTrend`. Given `onClick` (Flutter: `onPressed`, SwiftUI:
`action`) it presses like the pressable card; without it, it is a plain
card that screen readers read as one group. Either way they read the
label, the value, then the trend, though the trend is drawn above them.

<!-- snippet: kmp/stat_bento -->
```kotlin
Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
    M3EStatBentoCard(
        label = "Spent",
        value = "$820",
        icon = Icons.Rounded.ShoppingCart,
        modifier = Modifier.weight(1f),
        trendLabel = "+12%",
        isNegativeTrend = true,
        onClick = openSpending,
    )
    M3EStatBentoCard(
        label = "Saved",
        value = "$310",
        icon = Icons.Rounded.Savings,
        modifier = Modifier.weight(1f),
        tone = M3EMetricTone.Positive,
    )
}
```

<!-- snippet: flutter/stat_bento -->
```dart
return Row(
  children: [
    Expanded(
      child: M3EStatBentoCard(
        label: 'Spent',
        value: r'$820',
        icon: Icons.shopping_cart_rounded,
        trendLabel: '+12%',
        isNegativeTrend: true,
        onPressed: openSpending,
      ),
    ),
    const SizedBox(width: 12),
    const Expanded(
      child: M3EStatBentoCard(
        label: 'Saved',
        value: r'$310',
        icon: Icons.savings_rounded,
        tone: M3EMetricTone.positive,
      ),
    ),
  ],
);
```

In SwiftUI the tones are the tint, iOS's green, indigo and the secondary
label colour, and the badge is a white SF Symbol on a square, as in
Settings. The card also takes an `amount` and a `currencyCode`, and
formats the amount itself.

<!-- snippet: swift/stat_bento -->
```swift
HStack(spacing: 12) {
    M3EStatBentoCard(
        "Spent",
        value: "$820",
        systemImage: "cart.fill",
        trend: "+12%",
        isNegativeTrend: true,
        action: openSpending
    )
    M3EStatBentoCard("Saved", value: "$310", systemImage: "banknote.fill", tone: .positive)
}
```

### Bar chart

Capsule bars in their tracks, with a readout of the selected bar above
them. The bar of the largest value reaches the top, however small the
values; a value that is not a number draws no bar. A bar grows or shrinks
to a new value on the theme's default spatial spring (at once under
reduced motion). Tapping a bar
selects it and plays a selection haptic; a tap between two bars picks the
nearer. Labels are drawn whole, on one line; when they do not all fit (the
days of a month on a phone), only every few is drawn, and always the
selected bar's. For assistive tech the bars are one choice, like radio
buttons, each named by its label, and the readout is a live region.

<!-- snippet: kmp/capsule_bar_chart -->
```kotlin
val week = listOf(
    M3EBarDatum(label = "Mon", value = 32f, formattedValue = "$32"),
    M3EBarDatum(label = "Tue", value = 18f, formattedValue = "$18"),
    M3EBarDatum(label = "Wed", value = 45f, formattedValue = "$45"),
)
var day by remember { mutableIntStateOf(week.lastIndex) }
M3ECapsuleBarChart(data = week, selectedIndex = day, onSelectIndex = { day = it })
```

<!-- snippet: flutter/capsule_bar_chart -->
```dart
static const week = [
  M3EBarDatum(label: 'Mon', value: 32, formattedValue: r'$32'),
  M3EBarDatum(label: 'Tue', value: 18, formattedValue: r'$18'),
  M3EBarDatum(label: 'Wed', value: 45, formattedValue: r'$45'),
];
int day = week.length - 1;

@override
Widget build(BuildContext context) {
  return M3ECapsuleBarChart(
    data: week,
    selectedIndex: day,
    onSelected: (index) => setState(() => day = index),
  );
}
```

In SwiftUI the bars are drawn with Swift Charts. VoiceOver reads each bar
as Swift Charts does and offers the chart's audio graph, and the readout is
adjustable: a swipe up or down selects the next or the previous bar.

<!-- snippet: swift/capsule_bar_chart -->
```swift
private let week = [
    M3EBarDatum(label: "Mon", value: 32, formattedValue: "$32"),
    M3EBarDatum(label: "Tue", value: 18, formattedValue: "$18"),
    M3EBarDatum(label: "Wed", value: 45, formattedValue: "$45"),
]
@State private var day = 2 // the last

var body: some View {
    M3ECapsuleBarChart(week, selection: $day)
}
```

### Pressable card

A card that shrinks slightly while pressed and springs back, and plays a
selection haptic when tapped, without a ripple. Screen readers read its
content as one tappable item.

<!-- snippet: kmp/pressable_card -->
```kotlin
M3EPressableCard(onClick = openBudget) {
    Column(Modifier.padding(16.dp)) {
        Text("Budget", style = M3EThemeTokens.typography.cardTitle)
        Text("$180 left", style = M3EThemeTokens.typography.supporting)
    }
}
```

<!-- snippet: flutter/pressable_card -->
```dart
return M3EPressableCard(
  onPressed: openBudget,
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Budget', style: context.m3eTypography.cardTitle),
        Text(r'$180 left', style: context.m3eTypography.supporting),
      ],
    ),
  ),
);
```

<!-- snippet: swift/pressable_card -->
```swift
@Environment(\.m3eTypography) private var type

var body: some View {
    M3EPressableCard(action: openBudget) {
        VStack(alignment: .leading) {
            Text("Budget").font(type.cardTitle)
            Text("$180 left").font(type.supporting)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
```

### Carousel

Items side by side, which grow as they come to their place and narrow as they
leave it. There are three, as Material has them: multi-browse, with large,
medium and small items; hero, a large one between two small; and uncontained,
items of one width that scroll freely. A flick goes to the next item, but in
the last.

In Compose they are Material's own. The Flutter kit's `M3ECarousel` has their
sizes, which Flutter's `CarouselView`, set by weights, has not: a port,
checked against Compose's code. The SwiftUI kit's has the same sizes with
iOS's corners and scrolling.

An item's content is as wide as a large item and shows its middle while the
item is narrow. What the item tells of itself (Compose's
`carouselItemDrawInfo`, Flutter's `info`, SwiftUI's `m3eCarouselItem` in the
environment) keeps a caption in sight. In SwiftUI all items are made at once:
it is for a few.

<!-- snippet: kmp/carousel -->
```kotlin
HorizontalMultiBrowseCarousel(
    state = rememberCarouselState { albums.size },
    preferredItemWidth = 186.dp,
    itemSpacing = 8.dp,
    modifier = Modifier.height(200.dp),
) { index ->
    Box(
        Modifier
            .fillMaxSize()
            .maskClip(MaterialTheme.shapes.extraLarge)
            .background(MaterialTheme.colorScheme.secondaryContainer),
    ) {
        Text(albums[index], Modifier.align(Alignment.BottomStart).padding(16.dp))
    }
}
```

<!-- snippet: flutter/carousel -->
```dart
return SizedBox(
  height: 200,
  child: M3ECarousel.multiBrowse(
    preferredItemWidth: 186,
    itemSpacing: 8,
    itemCount: albums.length,
    itemBuilder: (context, index, info) => ColoredBox(
      color: cs.secondaryContainer,
      // The caption stays in sight, and fades as its item narrows; a
      // screen reader still says it.
      child: ListenableBuilder(
        listenable: info,
        builder: (context, caption) => Transform.translate(
          offset: Offset(info.inset, 0),
          child: Opacity(
            opacity: info.shownFraction,
            alwaysIncludeSemantics: true,
            child: caption,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(albums[index]),
          ),
        ),
      ),
    ),
  ),
);
```

<!-- snippet: swift/carousel -->
```swift
@State private var album = 0

var body: some View {
    M3ECarousel(albums, style: .hero, selection: $album) { album in
        Rectangle()
            .fill(.tint.opacity(0.3))
            .overlay(alignment: .bottomLeading) { AlbumCaption(name: album.name) }
            // Also while the caption has faded.
            .accessibilityElement()
            .accessibilityLabel(album.name)
    }
    .frame(height: 200)
}

/// Stays in sight, and fades as its item narrows.
struct AlbumCaption: View {
    let name: String
    @Environment(\.m3eCarouselItem) private var item

    var body: some View {
        Text(name)
            .padding()
            .opacity(item.shownFraction)
            .padding(.leading, item.inset)
    }
}
```

## Badges and shapes

`M3EIconBadge` is a small tonal square with an icon. `M3EScallopedBadge`
puts an icon in one of Material's `MaterialShapes` (a 12-sided cookie by
default), and pops when its tab becomes current again.

<!-- snippet: kmp/badges -->
```kotlin
@OptIn(ExperimentalMaterial3ExpressiveApi::class) // MaterialShapes is experimental
@Composable
fun CategoryBadges() {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
        M3EIconBadge(icon = Icons.Rounded.Restaurant)
        M3EScallopedBadge(icon = Icons.Rounded.Star)
        M3EScallopedBadge(icon = Icons.Rounded.Add, shape = MaterialShapes.Sunny)
    }
}
```

<!-- snippet: flutter/badges -->
```dart
return Row(
  children: [
    const M3EIconBadge(Icons.restaurant_rounded),
    const M3EScallopedBadge(child: Icon(Icons.star_rounded)),
    M3EScallopedBadge(
      shape: MaterialShapes.sunny,
      child: const Icon(Icons.add_rounded),
    ),
  ],
);
```

In Compose, `MaterialShapes` needs `ExperimentalMaterial3ExpressiveApi`, as
above.

The SwiftUI kit has `M3EIconBadge` only, drawn as iOS's Settings draws
its icons: a white SF Symbol on a square in the tint. The scalloped badge
belongs to Material's look and stays in the other two kits.

<!-- snippet: swift/badges -->
```swift
HStack(spacing: 12) {
    M3EIconBadge(systemImage: "fork.knife")
    M3EIconBadge(systemImage: "star.fill", tint: .orange)
}
```

The Flutter and KMP kits also have decorative shapes from the app the
Flutter kit came from, drawn the same in each: `M3EExpressiveShapes` (a
set of ten: a cookie and a clover from `MaterialShapes`, a soft hexagon, a
scalloped stamp, a ticket, a leaf, an arch, two with cut corners and a
stadium), `M3EExpressiveBadge` (a badge in any shape, with
`M3EScallopedBadge`'s pop, which it also plays when its shape or its
`pulseKey` changes), `M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`,
`M3ETicketNotchBorder`, `M3EWaveFillClipper` and `M3EBottomWaveFillClipper`
(fills that grow with a wavy edge), and `M3EDashedVerticalLine` (a
ticket's tear line). In Compose each of the shapes and clippers is a
`Shape` (give a clipper to `Modifier.clip`), and `M3EExpressiveShapes`
needs no opt-in; in Flutter they are `ShapeBorder`s and `CustomClipper`s.
`M3EWaveFillClipper`'s fill grows from the right in right-to-left layouts:
in Compose on its own, as a shape is drawn for the layout direction; in
Flutter give it `textDirection: Directionality.of(context)`, as a clipper
cannot read it. Of these, the SwiftUI kit has only `M3EDashedVerticalLine`.

<!-- snippet: kmp/expressive_shapes -->
```kotlin
Row {
    M3EExpressiveBadge(shape = M3EExpressiveShapes.clover, size = 56.dp) {
        Icon(Icons.Rounded.Eco, contentDescription = null) // tinted onPrimaryContainer
    }
    Surface(shape = M3ETicketNotchBorder(), color = MaterialTheme.colorScheme.tertiaryContainer) {
        Text("Ticket", Modifier.padding(horizontal = 20.dp, vertical = 12.dp))
    }
}
```

<!-- snippet: flutter/expressive_shapes -->
```dart
final colors = Theme.of(context).colorScheme;
return Row(
  children: [
    M3EExpressiveBadge(
      size: 56,
      color: colors.primaryContainer,
      shape: M3EExpressiveShapes.clover,
      child: Icon(Icons.eco_rounded, color: colors.onPrimaryContainer),
    ),
    Material(
      shape: const M3ETicketNotchBorder(),
      color: colors.tertiaryContainer,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text('Ticket'),
      ),
    ),
  ],
);
```
