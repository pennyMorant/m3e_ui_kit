# Empty, error and loading states

## Empty state

A card for a list with nothing in it yet, with an optional action. Its
action button, like the error state's retry button, plays a light haptic,
and squeezes to 8dp corners while pressed (`ButtonDefaults.shapes()`).

<!-- picture: empty_state -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/empty_state-material-dark.webp"><img src="../images/empty_state-material-light.webp" width="360" alt="Empty state, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/empty_state-ios-dark.webp"><img src="../images/empty_state-ios-light.webp" width="360" alt="Empty state, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Error state

A card for content that failed to load, with a retry button.
`M3EErrorStateCard` stands for a whole page, and `M3EInlineErrorCard` for one
section of a page that did load: a message on a light `errorContainer` wash
with a tonal retry button. Both retry labels default to the kit's
translated "Retry". The page card's button takes an icon too (Compose and
Flutter `retryIcon`, SwiftUI `retrySystemImage`).

<!-- picture: error_state -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/error_state-material-dark.webp"><img src="../images/error_state-material-light.webp" width="360" alt="Error state, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/error_state-ios-dark.webp"><img src="../images/error_state-ios-light.webp" width="360" alt="Error state, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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
  spacing: 16,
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

## Loading

`M3EPageSkeleton` is a placeholder for a whole page: a hero card, two tiles
and two list items, pulsing together. `M3EPulseBox` is one placeholder block
of your own size, for loading layouts of your own; in Flutter its parent
sets its width. The pulse stands still under reduced motion and in a hidden
tab. To screen readers the skeleton is one indeterminate progress
indicator that says "In progress" (进行中, 處理中), and its blocks are
skipped.

<!-- picture: loading -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/loading-material-dark.webp"><img src="../images/loading-material-light.webp" width="360" alt="Loading, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/loading-ios-dark.webp"><img src="../images/loading-ios-light.webp" width="360" alt="Loading, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Pull to refresh

Pulling a list down past its top brings out an indicator, and letting go
once it is far enough refreshes. There are two: Compose's default, an arrow
that becomes a spinner, and the Expressive loading indicator, which takes
shape as it is pulled.

In Compose it is Material's own, and you say when the refresh is running;
the loading indicator is still experimental there. In the Flutter kit's port
the refresh is a `Future`, as with Flutter's `RefreshIndicator`, and
`M3EPullToRefreshBoxState.show` starts one without a pull.

<!-- picture: pull_to_refresh -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/pull_to_refresh-material-dark.webp"><img src="../images/pull_to_refresh-material-light.webp" width="360" alt="Pull to refresh, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Staggered entrance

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
