import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'catalog_page.dart';
import 'kit_page.dart';
import 'overview_page.dart';
import 'shared.dart';
import 'theme_page.dart';

/// The example app: the KMP sample (`M3ESampleApp`) in Flutter. Its theme
/// follows the Theme page's settings.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final SampleSettings _settings = SampleSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp(
        title: 'm3e_ui_kit',
        // Compose's MaterialTheme swaps its colours at once; MaterialApp
        // would lerp the whole theme over 200ms.
        themeAnimationStyle: AnimationStyle.noAnimation,
        themeMode: _settings.themeMode,
        theme: M3ETheme.light(
          useDynamicColor: _settings.useDynamicColor,
          seedColor: _settings.seedColor,
        ),
        darkTheme: M3ETheme.dark(
          useDynamicColor: _settings.useDynamicColor,
          seedColor: _settings.seedColor,
        ),
        home: SampleShell(settings: _settings),
      ),
    );
  }
}

/// The sample's screen: the shell app bar over the spring tab stack, the
/// floating nav bar and the FAB menu over the content at the bottom, and the
/// dialogs, sheet and snackbars the pages open.
class SampleShell extends StatefulWidget {
  const SampleShell({super.key, required this.settings});

  final SampleSettings settings;

  @override
  State<SampleShell> createState() => _SampleShellState();
}

class _SampleShellState extends State<SampleShell> {
  int _currentIndex = 0;
  bool _fabExpanded = false;

  final GlobalKey<M3ESnackBarHostState> _snackBars = GlobalKey();
  String _sort = 'Date';

  /// Shows [message] at once, in place of any on screen, as the KMP
  /// sample's.
  void _showSnack(String message) {
    _snackBars.currentState!
      ..dismissCurrent()
      ..show(
        message: message,
        icon: Icons.auto_awesome_rounded,
        actionLabel: 'Dismiss',
        duration: const Duration(seconds: 4),
      );
  }

  Future<void> _showOptions() async {
    final sort = await showM3EOptionSheet<String>(
      context,
      title: 'Sort by',
      items: const ['Date', 'Amount', 'Category'],
      selectedValue: _sort,
      labelBuilder: (item) => item,
      supportingBuilder: (item) => item == 'Date' ? 'Newest first' : null,
    );
    if (sort == null || !mounted) return;
    setState(() => _sort = sort);
    _showSnack('Sorted by $sort');
  }

  Future<void> _showConfirm() async {
    await showM3EConfirmDialog(
      context,
      title: 'M3E Expressive Dialog',
      message:
          'Centered tonal icon badge, 28dp rounded surface, and full-pill '
          'action buttons.',
      cancelLabel: 'Cancel',
      confirmLabel: 'Got it',
      icon: Icons.shield_rounded,
    );
  }

  Future<void> _showDestructive() async {
    final deleted = await showM3EConfirmDialog(
      context,
      title: 'Delete Snapshot?',
      message:
          'Demonstrates the destructive semantic variant with errorContainer '
          'icon badge.',
      cancelLabel: 'Cancel',
      confirmLabel: 'Delete',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (deleted && mounted) _showSnack('Snapshot deleted');
  }

  /// The KMP sample's quick entry sheet.
  Future<void> _showSheet() async {
    final saved = await showM3EBottomSheet<String>(
      context,
      title: 'Quick Entry Sheet',
      subtitle: '28dp top corners, adaptive scrim & IME-safe padding.',
      builder: (context) => const _QuickEntryForm(),
    );
    if (saved != null && mounted) _showSnack('Saved \$$saved');
  }

  void _closeFabThen(VoidCallback action) {
    setState(() => _fabExpanded = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reducedMotion = m3eReducedMotionOf(context);
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Its snack bars show above the floating bar.
          M3ESnackBarHost(
            key: _snackBars,
            child: Scaffold(
              appBar: M3EShellAppBar(
                title: sampleDestinations[_currentIndex].label,
              ),
              body: M3ESpringSlideTabStack(
                currentIndex: _currentIndex,
                children: [
                  OverviewPage(onShowSnack: _showSnack),
                  KitPage(
                    onShowConfirm: _showConfirm,
                    onShowDestructive: _showDestructive,
                    onShowSheet: _showSheet,
                    onShowOptions: _showOptions,
                    onShowSnack: _showSnack,
                  ),
                  const CatalogPage(),
                  ThemePage(settings: widget.settings),
                ],
              ),
            ),
          ),
          // The scrim behind the open FAB menu: a tap on it closes the menu.
          IgnorePointer(
            ignoring: !_fabExpanded,
            child: AnimatedOpacity(
              opacity: _fabExpanded ? 1 : 0,
              duration: reducedMotion
                  ? Duration.zero
                  : Duration(milliseconds: _fabExpanded ? 180 : 150),
              curve: Curves.fastOutSlowIn,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _fabExpanded = false),
                child: ColoredBox(color: cs.scrim.withValues(alpha: 0.28)),
              ),
            ),
          ),
          // The FAB menu sits over the content at the bottom end, with
          // Material's own FAB margins (16dp at the sides and below). The
          // bar is centred in the space to its start side, 16dp up to match.
          SafeArea(
            top: false,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 16 + 64 + 16,
                      bottom: 16,
                    ),
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      heightFactor: 1,
                      child: M3EShellNavBar(
                        currentIndex: _currentIndex,
                        destinations: sampleDestinations,
                        onDestinationSelected: (index) => setState(() {
                          _fabExpanded = false;
                          _currentIndex = index;
                        }),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: M3EExpandableFab(
                    expanded: _fabExpanded,
                    onToggle: () =>
                        setState(() => _fabExpanded = !_fabExpanded),
                    actions: [
                      M3EFabAction(
                        label: 'Bottom Sheet',
                        icon: Icons.tune_rounded,
                        onTap: () => _closeFabThen(_showSheet),
                      ),
                      M3EFabAction(
                        label: 'Confirm Dialog',
                        icon: Icons.auto_awesome_rounded,
                        onTap: () => _closeFabThen(_showConfirm),
                      ),
                      M3EFabAction(
                        label: 'Destructive',
                        icon: Icons.delete_outline_rounded,
                        onTap: () => _closeFabThen(_showDestructive),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The quick entry sheet's form: an amount and a note, saved with the kit's
/// confirm button. Pops with the amount when saved.
class _QuickEntryForm extends StatefulWidget {
  const _QuickEntryForm();

  @override
  State<_QuickEntryForm> createState() => _QuickEntryFormState();
}

class _QuickEntryFormState extends State<_QuickEntryForm> {
  String _amount = '145.00';
  String _note = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        M3EAmountField(
          value: _amount,
          onChanged: (text) => setState(() => _amount = text),
          labelText: 'Amount',
        ),
        const SizedBox(height: 12),
        M3EInputField(
          value: _note,
          onChanged: (text) => setState(() => _note = text),
          labelText: 'Note',
          hintText: 'e.g. Fuel or supplies',
        ),
        const SizedBox(height: 18),
        M3EConfirmButton(
          label: 'Save Entry',
          onPressed: () => Navigator.of(context).pop(_amount),
        ),
      ],
    );
  }
}
