# Dialogs, sheets and messages

## Confirm dialog

Asks before an action: an optional icon badge, a title, a message and two
full-pill buttons, which squeeze to 8dp corners while pressed
(`ButtonDefaults.shapes()`). `isDestructive` colours the confirm button as an error.
Pass `null` as the cancel label for a single button. The buttons sit side by
side; where a label would not fit there on one line, they stack, the
confirm button on top.

In Compose it is a composable you show while a flag is set, and both
callbacks must clear it. In Flutter it is a function that shows the dialog
and returns whether the user confirmed.

In SwiftUI it is a modifier that shows iOS's own alert while a binding is
true; either button closes it by itself. An alert has no icon, so there is
none. For a single button pass `showsCancelButton: false`, except in a
destructive alert: an alert does not close on a tap outside it, so a
destructive one always keeps its cancel button.

<!-- picture: confirm_dialog -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/confirm_dialog-material-dark.webp"><img src="../images/confirm_dialog-material-light.webp" width="360" alt="Confirm dialog, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/confirm_dialog-ios-dark.webp"><img src="../images/confirm_dialog-ios-light.webp" width="360" alt="Confirm dialog, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Bottom sheet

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

<!-- picture: bottom_sheet -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/bottom_sheet-material-dark.webp"><img src="../images/bottom_sheet-material-light.webp" width="360" alt="Bottom sheet, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/bottom_sheet-ios-dark.webp"><img src="../images/bottom_sheet-ios-light.webp" width="360" alt="Bottom sheet, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Bottom sheet that stays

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

<!-- picture: bottom_sheet_scaffold -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/bottom_sheet_scaffold-material-dark.webp"><img src="../images/bottom_sheet_scaffold-material-light.webp" width="360" alt="Bottom sheet that stays, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Option sheet

A bottom sheet to choose one of a list from, in place of a dropdown. The
options are segmented list items, each with an optional line under it and
an icon; the selected one has a check mark. Choosing plays a selection
haptic and closes the sheet, also for the option already selected. A long
list scrolls, and in Compose and Flutter opens at the selected option. In
SwiftUI the options are rows on one card, with iOS's checkmark in the tint.

<!-- picture: option_sheet -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/option_sheet-material-dark.webp"><img src="../images/option_sheet-material-light.webp" width="360" alt="Option sheet, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/option_sheet-ios-dark.webp"><img src="../images/option_sheet-ios-light.webp" width="360" alt="Option sheet, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Floating snack bar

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

<!-- picture: floating_snack_bar -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/floating_snack_bar-material-dark.webp"><img src="../images/floating_snack_bar-material-light.webp" width="360" alt="Floating snack bar, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/floating_snack_bar-ios-dark.webp"><img src="../images/floating_snack_bar-ios-light.webp" width="360" alt="Floating snack bar, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Snack bar host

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

## Rich tooltip

A small card that explains the thing it is beside, with a title and an
action if you like. It shows on a long press or under a mouse, and goes
after a moment; a persistent one stays until a tap elsewhere. For a name
alone, use the plain tooltip, Compose's `PlainTooltip` or Flutter's
`Tooltip`, which has its look in the kit's theme.

<!-- picture: rich_tooltip -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/rich_tooltip-material-dark.webp"><img src="../images/rich_tooltip-material-light.webp" width="360" alt="Rich tooltip, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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
