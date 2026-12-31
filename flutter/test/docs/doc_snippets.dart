// The examples in the guide in docs/, each between its [START name] and
// [END name] (tools/check_docs.py keeps the guide word for word in step with
// them). doc_snippets_test.dart renders every one.
//
// Examples that keep state show the body of a State class.

import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// ----------------------------------------------------------------- theming

// [START theme_app]
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await M3EDynamicColor.load(); // the system's dynamic colours; no-op off Android
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: M3ETheme.light(),
      darkTheme: M3ETheme.dark(),
      home: const Scaffold(
        appBar: M3EShellAppBar(title: 'Overview'),
        body: Text('Hello'),
      ),
    );
  }
}
// [END theme_app]

Widget themeOptionsSnippet() {
  // [START theme_options]
  // Without dynamic colour, the scheme is generated from the seed.
  const seed = Color(0xFF6750A4);
  final app = MaterialApp(
    themeMode: ThemeMode.dark, // light, dark, or system (the default)
    theme: M3ETheme.light(
      seedColor: seed,
      // The default, true, takes the system's dynamic colours on Android 12+.
      useDynamicColor: false,
      // The default is expressive.
      schemeVariant: DynamicSchemeVariant.tonalSpot,
    ),
    darkTheme: M3ETheme.dark(
      seedColor: seed,
      useDynamicColor: false,
      schemeVariant: DynamicSchemeVariant.tonalSpot,
    ),
    home: const Text('Themed'),
  );
  // [END theme_options]
  return app;
}

Widget kitTypeScaleSnippet() {
  // [START kit_type_scale]
  // Material's widgets in the kit's scale too, as the kit's own are.
  final app = MaterialApp(
    theme: M3ETheme.light(textTheme: M3ETextTheme.build()),
    darkTheme: M3ETheme.dark(textTheme: M3ETextTheme.build()),
    home: const Text('Themed'),
  );
  // [END kit_type_scale]
  return app;
}

ColorScheme seedSchemeSnippet() {
  // [START seed_scheme]
  final scheme = seedColorScheme(
    seedColor: const Color(0xFF6750A4),
    brightness: Brightness.light,
  );
  // [END seed_scheme]
  return scheme;
}

Widget extendedColorsSnippet(BuildContext context) {
  // [START extended_colors]
  final colors = Theme.of(context).colorScheme; // the kit's roles extend it
  return Material(
    color: colors.heroSurface,
    shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text('This month', style: TextStyle(color: colors.onHeroSurface)),
    ),
  );
  // [END extended_colors]
}

Widget typographySnippet(BuildContext context) {
  // [START typography]
  final type = context.m3eTypography;
  return Column(
    children: [
      Text('Overview', style: type.pageTitle),
      Text('Groceries', style: type.listTitle),
      Text('12 entries', style: type.supporting),
      Text(
        "Material's own styles work too",
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    ],
  );
  // [END typography]
}

Widget radiusSnippet(BuildContext context) {
  // [START radius]
  return Card(
    shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: M3ERadius.controlBorder,
        ),
        child: const SizedBox.square(dimension: 40),
      ),
    ),
  );
  // [END radius]
}

Widget motionSchemeSnippet() {
  // [START motion_scheme]
  // Calmer motion: Material's standard springs instead of the expressive ones.
  final app = MaterialApp(
    theme: M3ETheme.light(motionScheme: M3EMotionScheme.standard),
    darkTheme: M3ETheme.dark(motionScheme: M3EMotionScheme.standard),
    home: const Text('Themed'),
  );
  // [END motion_scheme]
  return app;
}

Widget reducedMotionSnippet(BuildContext context, {required bool selected}) {
  // [START reduced_motion]
  final reduceMotion = m3eReducedMotionOf(context);
  return AnimatedScale(
    scale: selected ? 1.1 : 1,
    duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
    curve: M3EEasing.easeOutCubic,
    child: const Icon(Icons.star_rounded),
  );
  // [END reduced_motion]
}

Widget hapticsSnippet(VoidCallback save) {
  // [START haptics]
  return FilledButton(
    onPressed: () {
      M3EHaptics.lightImpact();
      save();
    },
    child: const Text('Save'),
  );
  // [END haptics]
}

void hapticsSettingSnippet({required bool hapticsOn}) {
  // [START haptics_setting]
  M3EHaptics.enabled = hapticsOn; // false silences every haptic the kit plays
  // [END haptics_setting]
}

// ---------------------------------------------------------------- controls

class ConfirmButtonDemo extends StatefulWidget {
  const ConfirmButtonDemo({super.key});

  @override
  State<ConfirmButtonDemo> createState() => _ConfirmButtonDemoState();
}

class _ConfirmButtonDemoState extends State<ConfirmButtonDemo> {
  // [START confirm_button]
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
  // [END confirm_button]
}

class PillSegmentedControlDemo extends StatefulWidget {
  const PillSegmentedControlDemo({super.key});

  @override
  State<PillSegmentedControlDemo> createState() =>
      _PillSegmentedControlDemoState();
}

class _PillSegmentedControlDemoState extends State<PillSegmentedControlDemo> {
  // [START pill_segmented_control]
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
  // [END pill_segmented_control]
}

class SelectablePillWrapDemo extends StatefulWidget {
  const SelectablePillWrapDemo({super.key});

  @override
  State<SelectablePillWrapDemo> createState() => _SelectablePillWrapDemoState();
}

class _SelectablePillWrapDemoState extends State<SelectablePillWrapDemo> {
  // [START selectable_pill_group]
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
  // [END selectable_pill_group]
}

class ExpandablePillTileDemo extends StatefulWidget {
  const ExpandablePillTileDemo({super.key});

  @override
  State<ExpandablePillTileDemo> createState() => _ExpandablePillTileDemoState();
}

class _ExpandablePillTileDemoState extends State<ExpandablePillTileDemo> {
  // [START expandable_pill_tile]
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
  // [END expandable_pill_tile]
}

Widget segmentedCardListSnippet(VoidCallback openCurrencyPicker) {
  // [START segmented_card_list]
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
  // [END segmented_card_list]
}

class FormDemo extends StatefulWidget {
  const FormDemo({super.key});

  @override
  State<FormDemo> createState() => _FormDemoState();
}

class _FormDemoState extends State<FormDemo> {
  // [START form]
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
  // [END form]
}

class PasswordDemo extends StatefulWidget {
  const PasswordDemo({super.key, required this.signIn});

  final ValueChanged<String> signIn;

  @override
  State<PasswordDemo> createState() => _PasswordDemoState();
}

class _PasswordDemoState extends State<PasswordDemo> {
  ValueChanged<String> get signIn => widget.signIn;

  // [START password]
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
  // [END password]
}

Widget addFabSnippet(VoidCallback addEntry) {
  // [START add_fab]
  return Scaffold(
    floatingActionButton: M3EAddFab(onPressed: addEntry, tooltip: 'Add entry'),
    body: const Center(child: Text('Entries')),
  );
  // [END add_fab]
}

// -------------------------------------------------------------- navigation

// [START nav_destinations]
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
// [END nav_destinations]

class NavBarDemo extends StatefulWidget {
  const NavBarDemo({super.key});

  @override
  State<NavBarDemo> createState() => _NavBarDemoState();
}

class _NavBarDemoState extends State<NavBarDemo> {
  // [START nav_bar]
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
  // [END nav_bar]
}

class StandardNavBarDemo extends StatefulWidget {
  const StandardNavBarDemo({super.key});

  @override
  State<StandardNavBarDemo> createState() => _StandardNavBarDemoState();
}

class _StandardNavBarDemoState extends State<StandardNavBarDemo> {
  // [START nav_bar_standard]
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
  // [END nav_bar_standard]
}

class FloatingFabMenuDemo extends StatefulWidget {
  const FloatingFabMenuDemo({
    super.key,
    required this.addExpense,
    required this.addIncome,
  });

  final VoidCallback addExpense;
  final VoidCallback addIncome;

  @override
  State<FloatingFabMenuDemo> createState() => _FloatingFabMenuDemoState();
}

class _FloatingFabMenuDemoState extends State<FloatingFabMenuDemo> {
  // [START floating_fab_menu]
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
  // [END floating_fab_menu]
}

Widget appBarsSnippet(BuildContext context, VoidCallback edit) {
  // [START app_bars]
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
  // [END app_bars]
}

// ------------------------------------------------------ dialogs and states

// [START confirm_dialog]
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
// [END confirm_dialog]

Widget emptyStateSnippet(VoidCallback addEntry) {
  // [START empty_state]
  return M3EEmptyStateCard(
    title: 'No entries yet',
    subtitle: 'Add your first expense to see it here.',
    actionLabel: 'Add expense',
    onAction: addEntry,
  );
  // [END empty_state]
}

Widget errorStateSnippet(VoidCallback reload) {
  // [START error_state]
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
  // [END error_state]
}

// ----------------------------------------------------------- data display

Widget currencyTextSnippet(BuildContext context) {
  // [START currency_text]
  return M3ECurrencyText(
    formatted: r'$1,234.56', // the app formats; the kit draws it
    style: context.m3eTypography.heroMetric,
    color: Theme.of(context).colorScheme.onSurface,
  );
  // [END currency_text]
}

Widget progressSnippet() {
  // [START progress]
  return const M3EGappedLinearProgress(value: 0.62);
  // [END progress]
}

Widget badgesSnippet() {
  // [START badges]
  return Row(
    spacing: 12,
    children: [
      const M3EIconBadge(Icons.restaurant_rounded),
      const M3EScallopedBadge(child: Icon(Icons.star_rounded)),
      M3EScallopedBadge(
        shape: MaterialShapes.sunny,
        child: const Icon(Icons.add_rounded),
      ),
    ],
  );
  // [END badges]
}

Widget loadingSnippet({required bool loading}) {
  // [START loading]
  return loading
      ? const M3EPageSkeleton() // a whole page's placeholder
      : const Text('Loaded');
  // [END loading]
}

Widget expressiveShapesSnippet(BuildContext context) {
  // [START expressive_shapes]
  final colors = Theme.of(context).colorScheme;
  return Row(
    spacing: 12,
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Text(
            'Ticket',
            style: TextStyle(color: colors.onTertiaryContainer),
          ),
        ),
      ),
    ],
  );
  // [END expressive_shapes]
}
