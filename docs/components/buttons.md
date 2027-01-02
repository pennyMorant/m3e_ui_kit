# Buttons and choices

## Confirm button

A full-width 52dp pill for a screen's main action, with a light haptic when
pressed. While pressed its corners squeeze in to 12dp, as Compose's
Expressive buttons do (`ButtonDefaults.shapesFor` its height), and round
out again on release. A label too long for one line, as with large text,
wraps and makes the button higher. While loading it shows a spinner instead
of its label and takes no presses, but keeps its size and colours, and
assistive tech still hears its label.

<!-- picture: confirm_button -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/confirm_button-material-dark.webp"><img src="../images/confirm_button-material-light.webp" width="360" alt="Confirm button, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/confirm_button-ios-dark.webp"><img src="../images/confirm_button-ios-light.webp" width="360" alt="Confirm button, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Pill segmented control

Connected pill segments for one choice among a few. The selected segment
turns into a full pill; its corners morph on the theme's fast spatial
spring and its colours change on the default effects spring (at once under
reduced motion). Each segment is drawn 40dp high inside a 48dp touch
target. `scrollable` and `equalWidth` fit more or longer labels.

<!-- picture: pill_segmented_control -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/pill_segmented_control-material-dark.webp"><img src="../images/pill_segmented_control-material-light.webp" width="360" alt="Pill segmented control, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/pill_segmented_control-ios-dark.webp"><img src="../images/pill_segmented_control-ios-light.webp" width="360" alt="Pill segmented control, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Selectable pills

A wrapping row of pills for one choice among many, 8dp apart both ways.
Choosing a pill plays a selection haptic; `enableHaptics` set to false
turns it off for one group.

<!-- picture: selectable_pill_group -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/selectable_pill_group-material-dark.webp"><img src="../images/selectable_pill_group-material-light.webp" width="360" alt="Selectable pills, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/selectable_pill_group-ios-dark.webp"><img src="../images/selectable_pill_group-ios-light.webp" width="360" alt="Selectable pills, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Expandable choice tile

A settings tile that shows its current choice as a badge and opens the
choices inline, as selectable pills, instead of in a sheet. Tapping the
tile or a choice plays a selection haptic; picking a choice, or tapping the
current one, closes it. It opens at once under reduced motion. In Compose
the tile is Material's `ListItem`, and screen readers get expand and
collapse actions on it.

<!-- picture: expandable_pill_tile -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/expandable_pill_tile-material-dark.webp"><img src="../images/expandable_pill_tile-material-light.webp" width="360" alt="Expandable choice tile, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/expandable_pill_tile-ios-dark.webp"><img src="../images/expandable_pill_tile-ios-light.webp" width="360" alt="Expandable choice tile, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Step slider card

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

<!-- picture: step_slider_card -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/step_slider_card-material-dark.webp"><img src="../images/step_slider_card-material-light.webp" width="360" alt="Step slider card, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/step_slider_card-ios-dark.webp"><img src="../images/step_slider_card-ios-light.webp" width="360" alt="Step slider card, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Slider

A plain slider is Material's own in both kits: Compose's `Slider`, and
Flutter's in the kit's theme. Two more forms are here. A centred slider's
bar grows from the middle to either side, for a value that goes both ways
from a neutral one, such as a balance. A vertical one runs down, or up from
the bottom, as a volume does.

In Compose they are Material's own. The Flutter kit has a port, `M3ESlider`
with `centered`, and `M3ESlider.vertical`. Its `trackSize` can be any of
Material's five, 16, 24, 40, 56 and 96, and the handle follows.

<!-- picture: slider -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/slider-material-dark.webp"><img src="../images/slider-material-light.webp" width="360" alt="Slider, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Range slider

A slider with two handles, for a range such as a price. In Compose and
Flutter it is Material's own `RangeSlider`. iOS has none, so the SwiftUI kit
draws one as iOS's slider: a thin track in the tint between two white
capsules. The handles stop at each other, and with a `step` on its stops.
VoiceOver finds each by itself.

<!-- picture: range_slider -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/range_slider-ios-dark.webp"><img src="../images/range_slider-ios-light.webp" width="360" alt="Range slider, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

<!-- snippet: swift/range_slider -->
```swift
@State private var price = 100.0...350.0

var body: some View {
    M3ERangeSlider("Price", range: $price, in: 0...500, step: 10) { "$\(Int($0))" }
}
```

## Add button

A large round `+` FAB without a shadow that plays a light haptic when
pressed. With `expanded` it turns `primary` and its `+` turns into an `×`,
with an overshooting pop (at once under reduced motion). `tooltip` names it
for screen readers and shows on a long press. In Compose it takes
`enabled`, which Material's `FloatingActionButton` lacks; in Flutter a null
`onPressed` disables it. Disabled, it is Material's disabled FAB (Material
Components' M3 FAB): an onSurface 12% container with an onSurface 38%
icon, as a disabled button's.

<!-- picture: add_fab -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/add_fab-material-dark.webp"><img src="../images/add_fab-material-light.webp" width="360" alt="Add button, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/add_fab-ios-dark.webp"><img src="../images/add_fab-ios-light.webp" width="360" alt="Add button, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Toggle buttons

A button that stays on or off. Off, it is a fully round pill; on, a
`primary` rounded square; while pressed its corners squeeze in, all on the
theme's springs (at once under reduced motion). The elevated, tonal and
outlined toggle buttons take the same arguments. Of Compose's five sizes,
Flutter's `size` picks one and sets the padding, icon size and type to
match; Compose sets them with `ButtonDefaults`' `…For(height)` functions.
Screen readers hear a checkbox, or a radio button in a group where one is
picked.

<!-- picture: toggle_button -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/toggle_button-material-dark.webp"><img src="../images/toggle_button-material-light.webp" width="360" alt="Toggle buttons, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Button groups

A row of buttons 12 apart. The one pressed grows by 15% and its neighbours
give way, on the theme's fast spatial spring. Items can share the width by weight,
and those that do not fit go into a menu behind a "More options" button
(in Compose, pass `ButtonGroupDefaults.OverflowIndicator` as the group's
`overflowIndicator`; Flutter shows it by default). Compose builds the
items in a scope (`clickableItem`, `toggleableItem`); Flutter takes a list
(`M3EButtonGroupItem.clickable`, `.toggleable`, `.custom`).

<!-- picture: button_group -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/button_group-material-dark.webp"><img src="../images/button_group-material-light.webp" width="360" alt="Button groups, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Split button

A main action and, 2 apart, a button for the actions related to it,
usually a menu, in filled, tonal, elevated or outlined style. Give both
buttons the same style. A checkable trailing button turns round while
checked, and its arrow turns over with it; pressed, each button's inner
corners grow.

<!-- picture: split_button -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/split_button-material-dark.webp"><img src="../images/split_button-material-light.webp" width="360" alt="Split button, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Menu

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

<!-- picture: dropdown_menu -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/dropdown_menu-material-dark.webp"><img src="../images/dropdown_menu-material-light.webp" width="360" alt="Menu, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Radio button

One choice of a few that are all in sight. In Compose it is Material's own.
Flutter's `Radio` is drawn 2 smaller than Compose's, so the Flutter kit has
`M3ERadioButton`, which is a `Radio` at Compose's size; the `RadioGroup`
above it holds the choice.

<!-- picture: radio_button -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/radio_button-material-dark.webp"><img src="../images/radio_button-material-light.webp" width="360" alt="Radio button, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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
