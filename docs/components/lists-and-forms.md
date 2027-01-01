# Lists and forms

## Segmented card list

Items stacked in one card with a 28dp outer radius and 3dp gaps between
them instead of dividers. In Compose you give an item count and build each
item; in Flutter you give the children and an optional section `title`.
`M3ESettingRow` (a row that opens something, with an optional icon badge,
a short value and a chevron) and `M3EToggleRow` (a whole row that is one
switch: one tap target that screen readers hear as a switch named by its
title) are made for it, and for the bottom sheet. Both play a selection
haptic. A setting row without an action (`onClick = null`, `onTap: null`, no
`action`) only shows something, such as the app's version: it can't be
tapped and has no chevron.

When the reader's text is half as large again or larger (in SwiftUI, at the
accessibility sizes), a setting row's value goes under its title. The
[form card](#text-fields)'s action and the inline error card's button go
under their texts in the same way, as does the expandable choice tile's
badge.

To disable a row:

- Compose: `enabled = false`.
- Flutter: `enabled: false` (setting row) or a null `onChanged` (toggle
  row).
- SwiftUI: `disabled(_:)`.

Compose and Flutter then draw every part of the row in Material's disabled
list-item colour (onSurface at 38%), badge included, and the switch in its
own disabled colours. SwiftUI draws the row's text in the tertiary colour
and its badge at half opacity. A disabled toggle row still reports whether
it is on.

<!-- picture: segmented_card_list -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/segmented_card_list-material-dark.webp"><img src="../images/segmented_card_list-material-light.webp" width="360" alt="Segmented card list, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/segmented_card_list-ios-dark.webp"><img src="../images/segmented_card_list-ios-light.webp" width="360" alt="Segmented card list, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## List items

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

<!-- picture: list_item -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/list_item-material-dark.webp"><img src="../images/list_item-material-light.webp" width="360" alt="List items, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Swipe to dismiss

A list item that is swiped sideways to delete or archive it, with an icon
behind it. Let go far enough, or flung, it slides out and the app is told;
otherwise it slides back.

In Compose it is Material's own, and the list closes the gap with
`animateItem`. The Flutter kit's port can do that itself with `collapse`.
When the swipe only did something to the item, bring it back with `reset()`,
on the state in Compose and on `M3ESwipeToDismissBoxState` in Flutter.

Someone on a screen reader can't swipe: offer the same action another way
too, such as from a menu.

<!-- picture: swipe_to_dismiss -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/swipe_to_dismiss-material-dark.webp"><img src="../images/swipe_to_dismiss-material-light.webp" width="360" alt="Swipe to dismiss, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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

## Text fields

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

<!-- picture: form -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/form-material-dark.webp"><img src="../images/form-material-light.webp" width="360" alt="Text fields, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/form-ios-dark.webp"><img src="../images/form-ios-light.webp" width="360" alt="Text fields, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

For a password, the field hides its text, tells a password manager what it
is for, and hands the keyboard's action key to the app. Compose takes these
as `OutlinedTextField` does (`visualTransformation`, `keyboardActions`) with
a `contentType`; Flutter has `obscureText`, `onSubmitted` and
`autofillHints`; SwiftUI has `isSecure`, and its own modifiers for the rest.
A button at the field's end shows the text.

To move the keyboard to a field, such as the first one in error, pass a
`focusNode` in Flutter, and use `Modifier.focusRequester` in Compose and
`focused(_:)` in SwiftUI.

<!-- snippet: kmp/password -->
```kotlin
var password by remember { mutableStateOf("") }
var shown by remember { mutableStateOf(false) }
M3EInputField(
    value = password,
    onValueChange = { password = it },
    label = "Password",
    visualTransformation = if (shown) VisualTransformation.None else PasswordVisualTransformation(),
    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Go),
    keyboardActions = KeyboardActions(onGo = { signIn(password) }),
    contentType = ContentType.Password,
    trailingIcon = {
        IconButton(onClick = { shown = !shown }) {
            Icon(
                if (shown) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility,
                contentDescription = if (shown) "Hide password" else "Show password",
            )
        }
    },
)
```

<!-- snippet: flutter/password -->
```dart
String password = '';
bool shown = false;

@override
Widget build(BuildContext context) {
  return M3EInputField(
    value: password,
    onChanged: (text) => setState(() => password = text),
    labelText: 'Password',
    obscureText: !shown,
    textInputAction: TextInputAction.go,
    onSubmitted: signIn,
    autofillHints: const [AutofillHints.password],
    suffixIcon: IconButton(
      onPressed: () => setState(() => shown = !shown),
      tooltip: shown ? 'Hide password' : 'Show password',
      icon: Icon(
        shown ? Icons.visibility_off_rounded : Icons.visibility_rounded,
      ),
    ),
  );
}
```

<!-- snippet: swift/password -->
```swift
@State private var password = ""
@State private var shown = false

var body: some View {
    M3EInputField("Password", text: $password, isSecure: !shown) {
        Button(shown ? "Hide password" : "Show password", systemImage: shown ? "eye.slash" : "eye") {
            shown.toggle()
        }
        .labelStyle(.iconOnly)
    }
    .textContentType(.password)
    .submitLabel(.go)
    .onSubmit(signIn)
}
```

## Search bar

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

<!-- picture: search_bar -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/search_bar-material-dark.webp"><img src="../images/search_bar-material-light.webp" width="360" alt="Search bar, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/search_bar-ios-dark.webp"><img src="../images/search_bar-ios-light.webp" width="360" alt="Search bar, SwiftUI"></picture><br><sub>SwiftUI</sub></td></tr></table>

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

## Search that opens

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

<!-- picture: search_view -->
<table><tr><td valign="top"><picture><source media="(prefers-color-scheme: dark)" srcset="../images/search_view-material-dark.webp"><img src="../images/search_view-material-light.webp" width="360" alt="Search that opens, Flutter and Compose"></picture><br><sub>Flutter and Compose</sub></td></tr></table>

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
