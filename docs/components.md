# Components

Every component of both kits, with an example in each kit that has it. Set
up the theme first ([Theming](theming.md)): the components read their
colours, type and haptics from it.

The examples use Material's rounded icons. In Compose they come from
`androidx.compose.material:material-icons-extended`, which the kit uses
inside but does not pass on: declare it yourself to use them. The Flutter
examples that keep state show the body of a `State` class.

- [Kits compared](#kits-compared)
- [Buttons and choices](#buttons-and-choices)
- [Lists and forms](#lists-and-forms)
- [Navigation](#navigation)
- [Dialogs, sheets and messages](#dialogs-sheets-and-messages)
- [Empty, error and loading states](#empty-error-and-loading-states)
- [Figures and charts](#figures-and-charts)
- [Badges and shapes](#badges-and-shapes)

## Kits compared

The kits look and behave the same where both have a component, under the
same name. Where the two frameworks differ in idiom, each kit follows its
own: Compose's `onClick` is Flutter's `onPressed` or `onTap`, a dialog is a
composable in Compose and a `show…` function in Flutter, and Compose's text
fields are components where Flutter's are a decoration for `TextField`.
Where Compose has a Material component that Flutter lacks, the Flutter kit
has a port of it (`M3EShortNavigationBar`, and `M3EFabMenu` and
`M3EToggleFab` under the FAB menu), and the KMP kit uses Compose's own.

| Component | Compose (KMP) | Flutter |
|---|---|---|
| Confirm button | `M3EConfirmButton` | `M3EConfirmButton` |
| Pill segmented control | `M3EPillSegmentedControl` | `M3EPillSegmentedControl` |
| Selectable pills | `M3ESelectablePillGroup`, `M3ESelectablePillChip` | `M3ESelectablePillGroup`, `M3ESelectablePillChip` |
| Expandable choice tile | `M3EExpandablePillTile` | `M3EExpandablePillTile` |
| Step slider card | `M3EStepSliderCard` | `M3EStepSliderCard` |
| Add button | `M3EAddFab` | `M3EAddFab` |
| Segmented card list | `M3ESegmentedCardList` | `M3ESegmentedCardList` |
| Setting and switch rows | `M3ESettingRow`, `M3EToggleRow` | `M3ESettingRow`, `M3EToggleRow` |
| Text fields | `M3EInputField`, `M3EAmountField` | `M3EInputDecoration` on a `TextField` |
| Form card | `M3EFormCard` | `M3EFormCard` |
| Search bar | `M3ESearchBar` | `M3ESearchBar` |
| Bottom navigation | `M3ENavBar` | `M3ENavBar` |
| The kit's floating bar | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) | `M3EShellNavBar` (+ `M3EShellNavBarStyle`) |
| Material's short bar | Compose's `ShortNavigationBar` | `M3EShortNavigationBar` (a port) |
| Tab stack | `M3ESpringSlideTabStack` | `M3ESpringSlideTabStack` |
| FAB menu | `M3EExpandableFab` | `M3EExpandableFab` (on `M3EFabMenu`, `M3EToggleFab`) |
| App bars | `M3EShellAppBar`, `M3ESecondaryAppBar` | `M3EShellAppBar`, `M3ESecondaryAppBar` |
| Confirm dialog | `M3EConfirmDialog` | `showM3EConfirmDialog` |
| Bottom sheet | `M3EBottomSheet` | `showM3EBottomSheet` |
| Floating snack bar | `M3EFloatingSnackBar` | `M3EFloatingSnackBar` |
| Empty state | `M3EEmptyStateCard` | `M3EEmptyStateCard` |
| Error state | `M3EErrorStateCard`, `M3EInlineErrorCard` | `M3EErrorStateCard`, `M3EInlineErrorCard` |
| Page skeleton | `M3EPageSkeleton`, `M3EPulseBox` | `M3EPageSkeleton`, `M3EPulseBox` |
| App loading screen | `M3EAppLoadingScreen` | `M3EAppLoadingScreen` |
| Staggered entrance | `M3EStaggeredEntrance` | `M3EStaggeredEntrance` |
| Currency text | `M3ECurrencyText` | `M3ECurrencyText` |
| Linear progress | `M3EGappedLinearProgress` | `M3EGappedLinearProgress` |
| Ring progress | `M3EAnimatedRingProgress` | `M3EAnimatedRingProgress` |
| Stat card | `M3EStatBentoCard` | `M3EStatBentoCard` |
| Bar chart | `M3ECapsuleBarChart` | `M3ECapsuleBarChart` |
| Pressable card | `M3EPressableCard` | `M3EPressableCard` |
| Badges | `M3EIconBadge`, `M3EScallopedBadge` | `M3EIconBadge`, `M3EScallopedBadge` |
| Decorative shapes | `M3EExpressiveShapes`, `M3EExpressiveBadge` and others | `M3EExpressiveShapes`, `M3EExpressiveBadge` and others |

Each component's own documentation (KDoc in the KMP kit, dartdoc in the
Flutter kit) describes every parameter.

## Buttons and choices

### Confirm button

A full-width 52dp pill for a screen's main action, with a light haptic when
pressed. While loading it shows a spinner instead of its label and takes no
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

The Flutter button also has a leading `icon`, a `loadingLabel` beside the
spinner and a success state (`M3EConfirmButtonState.success`, with a
`successLabel` and a drawn checkmark).

### Pill segmented control

Connected pill segments for one choice among a few. The selected segment
turns into a full pill; colours and corners animate over 180ms (at once
under reduced motion). Each segment is drawn 40dp high inside a 48dp touch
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

Both groups also take an icon per item (Compose `iconOf`, Flutter
`iconBuilder`), a callback for tapping the selected pill again
(`onReselect`, `onReselected`) and an outlined style for unselected pills
(`M3ESelectablePillStyle.FilledSelectedOutlineRest`,
`.filledSelectedOutlineRest`).

`M3ESelectablePillChip` is one pill on its own, for a layout of your own.
Tapping an unselected pill plays a selection haptic and selects it; tapping
the selected one calls the reselect callback instead, without a haptic. In
Compose it is a radio button, so put the pills in a
`Modifier.selectableGroup()`.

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

### Step slider card

A card with a title, Material's slider and its value, which counts to a new
value through the stops between. Each kit counts the stops as its own
`Slider` does: Compose's `steps` is the number of stops between the two
ends, Flutter's `divisions` the number of intervals (one more than
`steps`). Reaching another stop plays a haptic tick; a continuous slider
(`steps = 0`, or no `divisions`) plays none, as Material's slider.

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

### Add button

A large round `+` FAB without a shadow that plays a light haptic when
pressed. With `expanded` it turns `primary` and its `+` turns into an `×`,
with an overshooting pop (at once under reduced motion). `tooltip` names it
for screen readers and shows on a long press. In Compose it takes
`enabled`, which Material's `FloatingActionButton` lacks; in Flutter a null
`onPressed` disables it.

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

### Text fields

The kit's fields are recessed (`insetSurfaceColor`, 18dp corners) with no
border until focused, then Compose's 2dp `primary` border.

In Compose they are components. The label sits above the field and names it
for assistive tech. `M3EAmountField` types in the `amountInput` style (with
tabular figures) after a currency symbol, and asks for a decimal keyboard.

In Flutter the same container and borders are an `InputDecoration` for any
`TextField`; `labelText` is Flutter's own floating label. A decoration
cannot set the text style, so give the field `body`, or `amountInput` for
an amount, yourself.

`M3EFormCard` groups fields in a `surfaceContainerLow` card with the kit's
card radius, under an optional title and trailing action. Its content is a
column: space the fields yourself.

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
return M3EFormCard(
  title: 'New expense',
  child: Column(
    children: [
      TextField(
        decoration: M3EInputDecoration.amount(
          context,
          labelText: 'Amount',
          currencySymbol: '€',
        ),
        style: context.m3eTypography.amountInput,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
      const SizedBox(height: 12),
      TextField(
        decoration: M3EInputDecoration.standard(
          context,
          labelText: 'Note',
          hintText: 'What was it for?',
        ),
        style: context.m3eTypography.body,
      ),
    ],
  ),
);
```

### Search bar

A borderless search capsule. The query you pass in is what it shows, so the
app can reject or trim an edit. The placeholder (Compose `placeholder`,
Flutter `hintText`; by default "Search..." or 搜索, 搜尋) also names the
field for assistive tech, and a clear button appears once there is a query.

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
keeps Material's look.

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

### Tab stack

Shows one tab at a time and slides between them with a spring, straight
from one tab to another, however far apart. A tab is built the first time
it is shown and then kept, with its state and scroll position.

Hidden tabs stay built, so their continuous animations would keep running.
The kit stops its own there. In Flutter a hidden tab is under
`TickerMode(enabled: false)`, which stops your `AnimationController`s too;
in Compose, read `LocalM3ETabActive` to pause your own work:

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

Each time a tab becomes current again, a counter goes up
(`LocalM3ETabActivationTick` in Compose, `M3ETabActivationScope` in
Flutter): the kit's badges replay their pop on it.

### FAB menu

The FAB beside the floating bar, as tall as it (64dp). It opens its actions
above it, as Material's FAB menu does. Close it yourself when an action is
chosen.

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
            .navigationBarsPadding()
            .padding(16.dp),
    )
}
```

<!-- snippet: flutter/floating_fab_menu -->
```dart
bool fabOpen = false;

@override
Widget build(BuildContext context) {
  return SafeArea(
    child: Align(
      alignment: AlignmentDirectional.bottomEnd,
      child: M3EExpandableFab(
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
    ),
  );
}
```

The Flutter kit's menu is built from ports of Compose's
`FloatingActionButtonMenu`, `FloatingActionButtonMenuItem` and
`ToggleFloatingActionButton` (`M3EFabMenu`, `M3EFabMenuItem`,
`M3EToggleFab`), which can be used on their own.

### App bars

`M3EShellAppBar` is a top-level page's: a flat bar with the title at the
start in `pageTitle`. `M3ESecondaryAppBar` is a page further in: a centred
title and a filled tonal back button.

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

The back button's name for assistive tech is `backContentDescription` in
Compose, which says "Back", or "返回" in Chinese, unless you pass the app's
own translation, and `backSemanticLabel` in Flutter, which defaults to
Material's localized back label. The kit's other built-in labels work the
same way in both kits: English, or Chinese (simplified or traditional) in
a Chinese locale, until you pass your own.

## Dialogs, sheets and messages

### Confirm dialog

Asks before an action: an optional icon badge, a title, a message and two
full-pill buttons. `isDestructive` colours the confirm button as an error.
Pass `null` as the cancel label for a single button.

In Compose it is a composable you show while a flag is set, and both
callbacks must clear it. In Flutter it is a function that shows the dialog
and returns whether the user confirmed.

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

### Bottom sheet

Material's modal bottom sheet with the kit's look: 28dp top corners, a drag
handle, a title (and optional subtitle), and padding for the keyboard and
the navigation bar. It opens fully expanded. In Compose it is a composable
you show while a flag is set; in Flutter, `showM3EBottomSheet` shows it and
returns what the sheet is popped with, or null when it is dismissed.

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

### Floating snack bar

A floating message pill with an optional icon and action. Screen readers
announce it when it appears. It sits 96dp up by default (`bottomClearance`)
to clear the floating navigation bar. It does not hide by itself: remove it
when its time is up, its action runs, or `onDismiss` is called. Place it
at the bottom of a `Box` (Compose) or `Stack` (Flutter).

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

## Empty, error and loading states

### Empty state

A card for a list with nothing in it yet, with an optional action. Its
action button, like the error state's retry button, plays a light haptic.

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

### Error state

A card for content that failed to load, with a retry button.
`M3EErrorStateCard` stands for a whole page, and `M3EInlineErrorCard` for one
section of a page that did load: a message on a light `errorContainer` wash
with a tonal retry button. Both retry labels default to the kit's
translated "Retry".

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
      retryLabel: 'Retry',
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

### Loading

`M3EPageSkeleton` is a placeholder for a whole page: a hero card, two tiles
and two list items, pulsing together. `M3EPulseBox` is one placeholder block
of your own size, for loading layouts of your own; in Flutter its parent
sets its width. The pulse stands still under reduced motion and in a hidden
tab.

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

### Staggered entrance

Lets the items of a list come in one after another: each fades in and
glides 12dp up, 30ms after the one before (no later than the ninth item).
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

## Figures and charts

### Currency text

Draws an amount the app has formatted. A two-digit fraction at the very end
(`.56`, `,00`) is dimmed, digits are tabular, and an amount too wide for its
space shrinks to fit rather than losing digits. Pass `dimCents = false`
where the dimmed digits would be too faint.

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

### Progress

`M3EGappedLinearProgress` is Compose's Expressive linear indicator: a gap
between the filled part and the track, round ends and a stop dot. Changes
animate with Material's spring. `M3EAnimatedRingProgress` is a large ring
with content in the middle (Compose `centerContent`, Flutter `child`),
drawn as Compose's circular indicator, with a gap between the filled arc
and the track. Both spring to each new value, at once under reduced motion,
and screen readers hear them as progress bars.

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

### Stat card

A tile for one figure: a label, the value, an icon badge in the colour of
its `tone` (`Primary`, `Positive` in `tertiary`, `Secondary`, or `Neutral`
in `onSurfaceVariant`, with no accent), and an optional trend pill, red
with `isNegativeTrend`. Given `onClick` (Flutter: `onPressed`) it presses
like the pressable card; without it, it is a plain card that screen readers
read as one group.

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

### Bar chart

Capsule bars in their tracks, with a readout of the selected bar above
them. A bar grows or shrinks to a new value over 420ms (at once under
reduced motion). Tapping a bar selects it and plays a selection haptic; a
tap between two bars picks the nearer. For assistive tech the bars are one
choice, like radio buttons, each named by its label, and the readout is a
live region.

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

Both kits also have decorative shapes from the app the Flutter kit came
from, drawn the same in each: `M3EExpressiveShapes` (a set of ten: a cookie
and a clover from `MaterialShapes`, a soft hexagon, a scalloped stamp, a
ticket, a leaf, an arch, two with cut corners and a stadium),
`M3EExpressiveBadge` (a badge in any shape, with `M3EScallopedBadge`'s
pop, which it also plays when its shape or its `pulseKey` changes),
`M3ESoftPolygonBorder`, `M3EScallopedStampPillBorder`,
`M3ETicketNotchBorder`, `M3EWaveFillClipper` and `M3EBottomWaveFillClipper`
(fills that grow with a wavy edge), and `M3EDashedVerticalLine` (a
ticket's tear line). In Compose each of the shapes and clippers is a
`Shape` (give a clipper to `Modifier.clip`), and `M3EExpressiveShapes`
needs no opt-in; in Flutter they are `ShapeBorder`s and `CustomClipper`s.
`M3EWaveFillClipper`'s fill grows from the right in right-to-left layouts:
in Compose on its own, as a shape is drawn for the layout direction; in
Flutter give it `textDirection: Directionality.of(context)`, as a clipper
cannot read it.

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
