// More examples for the guide in docs/, each between its [START name] and
// [END name], as in doc_snippets.dart: the search bar, the step slider card,
// the setting and switch rows, the bottom sheet, the floating snack bar and
// the app loading screen. doc_snippets_controls_test.dart renders every
// one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------- controls

class StepSliderCardDemo extends StatefulWidget {
  const StepSliderCardDemo({super.key});

  @override
  State<StepSliderCardDemo> createState() => _StepSliderCardDemoState();
}

class _StepSliderCardDemoState extends State<StepSliderCardDemo> {
  // [START step_slider_card]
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
  // [END step_slider_card]
}

// ------------------------------------------------------- lists and forms

class SettingRowsDemo extends StatefulWidget {
  const SettingRowsDemo({super.key, required this.openCurrencyPicker});

  final VoidCallback openCurrencyPicker;

  @override
  State<SettingRowsDemo> createState() => _SettingRowsDemoState();
}

class _SettingRowsDemoState extends State<SettingRowsDemo> {
  // [START setting_rows]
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
  // [END setting_rows]
}

class SearchBarDemo extends StatefulWidget {
  const SearchBarDemo({super.key});

  @override
  State<SearchBarDemo> createState() => _SearchBarDemoState();
}

class _SearchBarDemoState extends State<SearchBarDemo> {
  // [START search_bar]
  String query = '';

  @override
  Widget build(BuildContext context) {
    return M3ESearchBar(
      query: query,
      onChanged: (value) => setState(() => query = value),
      hintText: 'Search entries',
    );
  }
  // [END search_bar]
}

class SearchViewDemo extends StatefulWidget {
  const SearchViewDemo({super.key});

  static const places = ['Berlin', 'Bern', 'Vienna'];

  @override
  State<SearchViewDemo> createState() => _SearchViewDemoState();
}

class _SearchViewDemoState extends State<SearchViewDemo> {
  List<String> get places => SearchViewDemo.places;

  // [START search_view]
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

  // [END search_view]
}

class CarouselDemo extends StatelessWidget {
  const CarouselDemo({super.key, this.albums = const ['Coast', 'Forest']});

  final List<String> albums;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    // [START carousel]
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
    // [END carousel]
  }
}

// ------------------------------------------------- sheets and messages

// [START bottom_sheet]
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
// [END bottom_sheet]

class FloatingSnackBarDemo extends StatefulWidget {
  const FloatingSnackBarDemo({super.key, required this.undo});

  final VoidCallback undo;

  @override
  State<FloatingSnackBarDemo> createState() => _FloatingSnackBarDemoState();
}

class _FloatingSnackBarDemoState extends State<FloatingSnackBarDemo> {
  // [START floating_snack_bar]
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
  // [END floating_snack_bar]
}

class ListItemDemo extends StatefulWidget {
  const ListItemDemo({super.key});

  @override
  State<ListItemDemo> createState() => _ListItemDemoState();
}

class _ListItemDemoState extends State<ListItemDemo> {
  // [START list_item]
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
  // [END list_item]
}

class MenuDemo extends StatefulWidget {
  const MenuDemo({super.key, required this.onShare});

  final VoidCallback onShare;

  @override
  State<MenuDemo> createState() => _MenuDemoState();
}

class _MenuDemoState extends State<MenuDemo> {
  // [START dropdown_menu]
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
  // [END dropdown_menu]
}

class RadioButtonDemo extends StatefulWidget {
  const RadioButtonDemo({super.key});

  @override
  State<RadioButtonDemo> createState() => _RadioButtonDemoState();
}

class _RadioButtonDemoState extends State<RadioButtonDemo> {
  // [START radio_button]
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
  // [END radio_button]
}

class SwipeDemo extends StatefulWidget {
  const SwipeDemo({super.key});

  @override
  State<SwipeDemo> createState() => _SwipeDemoState();
}

class _SwipeDemoState extends State<SwipeDemo> {
  // [START swipe_to_dismiss]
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
  // [END swipe_to_dismiss]
}

class SlidersDemo extends StatefulWidget {
  const SlidersDemo({super.key});

  @override
  State<SlidersDemo> createState() => _SlidersDemoState();
}

class _SlidersDemoState extends State<SlidersDemo> {
  // [START slider]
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
  // [END slider]
}

class RichTooltipDemo extends StatefulWidget {
  const RichTooltipDemo({super.key, required this.onLearnMore});

  final VoidCallback onLearnMore;

  @override
  State<RichTooltipDemo> createState() => _RichTooltipDemoState();
}

class _RichTooltipDemoState extends State<RichTooltipDemo> {
  // [START rich_tooltip]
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
  // [END rich_tooltip]
}

class BottomSheetScaffoldDemo extends StatefulWidget {
  const BottomSheetScaffoldDemo({super.key, required this.tracks});

  final List<String> tracks;

  @override
  State<BottomSheetScaffoldDemo> createState() =>
      _BottomSheetScaffoldDemoState();
}

class _BottomSheetScaffoldDemoState extends State<BottomSheetScaffoldDemo> {
  List<String> get tracks => widget.tracks;

  // [START bottom_sheet_scaffold]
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
  // [END bottom_sheet_scaffold]
}

Widget tabsSnippet() {
  // [START tabs]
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
  // [END tabs]
}

Widget pullToRefreshSnippet(
  List<String> entries,
  Future<void> Function() reload,
) {
  // [START pull_to_refresh]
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
  // [END pull_to_refresh]
}

class OptionSheetDemo extends StatefulWidget {
  const OptionSheetDemo({super.key});

  @override
  State<OptionSheetDemo> createState() => _OptionSheetDemoState();
}

class _OptionSheetDemoState extends State<OptionSheetDemo> {
  // [START option_sheet]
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
  // [END option_sheet]
}

// [START snack_bar_host]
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
// [END snack_bar_host]

// -------------------------------------------------------------- loading

Widget appLoadingSnippet() {
  // [START app_loading]
  return const M3EAppLoadingScreen(icon: Icons.wallet_rounded);
  // [END app_loading]
}
