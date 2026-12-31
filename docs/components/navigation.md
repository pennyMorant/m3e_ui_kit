# Navigation

## Bottom navigation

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

<!-- picture: nav_bar -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/nav_bar-material-dark.webp"><img src="../images/nav_bar-material-light.webp" width="360" alt="Bottom navigation, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/nav_bar-ios-dark.webp"><img src="../images/nav_bar-ios-light.webp" width="360" alt="Bottom navigation, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

<!-- picture: nav_bar_standard -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/nav_bar_standard-material-dark.webp"><img src="../images/nav_bar_standard-material-light.webp" width="360" alt="Bottom navigation, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Navigation for any window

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

<!-- picture: navigation_suite -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/navigation_suite-material-dark.webp"><img src="../images/navigation_suite-material-light.webp" width="360" alt="Navigation for any window, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Wide navigation rail

A navigation rail for tablets and desktops. Collapsed it is 96 wide with
the labels under the icons; expanded it springs to 220–360 wide with the
labels beside them, and the items follow. The app holds whether it is
expanded (in Compose, a `WideNavigationRailState`), for example toggled by
a menu button in the header. Put it at the start of a row, with the page
taking the rest of the width.

<!-- picture: wide_navigation_rail -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/wide_navigation_rail-material-dark.webp"><img src="../images/wide_navigation_rail-material-light.webp" width="360" alt="Wide navigation rail, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Drag handle

The handle between two panes that the user drags to resize them: a thin
outlined pill, 4 by 48, which widens to 12 by 52 while pressed or dragged,
in a 48 touch target. The app moves the split as it is dragged: Compose's
handle only draws, and takes the drag from a `draggable` modifier that
shares its interaction source; Flutter's reports it to `onDragUpdate`. Give
it a label and an action for screen readers to move the split without
dragging (in Compose, a `semantics` modifier with an `onClick`; in
Flutter, `semanticLabel` and `onPressed`, which a tap also runs).

<!-- picture: vertical_drag_handle -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/vertical_drag_handle-material-dark.webp"><img src="../images/vertical_drag_handle-material-light.webp" width="360" alt="Drag handle, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Tabs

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

<!-- picture: tabs -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/tabs-material-dark.webp"><img src="../images/tabs-material-light.webp" width="360" alt="Tabs, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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
[pill segmented control](buttons.md#pill-segmented-control).

## Tab stack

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

## FAB menu

The FAB beside the floating bar, as tall as it (64dp). It opens its actions
above it, as Material's FAB menu does. Close it yourself when an action is
chosen; Android's back closes it too, before it leaves the page. It keeps Material's 16dp margins itself, so add none; in Flutter,
`M3EFabMenuLocation` lets it be a `Scaffold`'s floating action button.

<!-- picture: expandable_fab -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/expandable_fab-material-dark.webp"><img src="../images/expandable_fab-material-light.webp" width="360" alt="FAB menu, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/expandable_fab-ios-dark.webp"><img src="../images/expandable_fab-ios-light.webp" width="360" alt="FAB menu, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Floating toolbar

A 64 high pill of actions that floats over the content, in standard
(`surfaceContainer`) or vibrant (`primaryContainer`) colours. While
expanded, optional leading and trailing groups spring open beside the main
actions. With its exit-always scroll behaviour it slides off screen as the
content is pulled up, returns as it is pulled down, settles fully shown or
hidden when the scroll ends, and can be dragged. In Flutter, pass the
behaviour's `handleScrollNotification` to a `NotificationListener` around
the scrolling content (Compose's `nestedScroll`).

<!-- picture: floating_toolbar -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/floating_toolbar-material-dark.webp"><img src="../images/floating_toolbar-material-light.webp" width="360" alt="Floating toolbar, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## App bars

`M3EShellAppBar` is a top-level page's: a flat bar with the title at the
start in `pageTitle`. `M3ESecondaryAppBar` is a page further in: a centred
title and a filled tonal back button, whose round corners squeeze in to 8dp
while it is pressed (`IconButtonDefaults.shapes()`).

<!-- picture: app_bars -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/app_bars-material-dark.webp"><img src="../images/app_bars-material-light.webp" width="360" alt="App bars, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/app_bars-ios-dark.webp"><img src="../images/app_bars-ios-light.webp" width="360" alt="App bars, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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
  body: const Center(child: Text('12 entries')),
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

## Material's app bars

Material's own Expressive top app bars, besides the kit's two above. The
small one is a 64 high row with an optional subtitle under the title;
`titleHorizontalAlignment` places both at the start, centre or end
(centred on the whole bar for as long as they clear the icon and the
actions). It turns `surfaceContainer` while the page scrolls under it: in
Compose with a scroll behaviour, in Flutter with
`notificationPredicate`.

The medium and large bars hold their title twice, large under the top row
and small, until they collapse unseen, in it. A small title that wraps, as a
long one does with large text, makes the top row taller and leaves a gap
over the back button, in Compose too. Give a title of unknown length
`maxLines = 1` and an ellipsis.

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

<!-- picture: medium_flexible_top_app_bar -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/medium_flexible_top_app_bar-material-dark.webp"><img src="../images/medium_flexible_top_app_bar-material-light.webp" width="360" alt="Material's app bars, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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
