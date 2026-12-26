import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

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

  /// Shows [message] at once, replacing any snackbar on screen, for 2.8s.
  ///
  /// The KMP sample shows the kit's `M3EFloatingSnackBar`, which the Flutter
  /// kit does not have; Material's [SnackBar] stands in, floating as
  /// [M3ETheme] makes it, 96dp up to clear the floating bar as the KMP one.
  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 2800),
          persist: false,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          action: SnackBarAction(label: 'Dismiss', onPressed: () {}),
        ),
      );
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

  /// The KMP sample's quick entry sheet. The kit's `M3EBottomSheet` is not in
  /// the Flutter kit; Material's modal bottom sheet stands in, with
  /// [M3ETheme]'s sheet theme (a drag handle, as Compose's
  /// `ModalBottomSheet` has by default).
  Future<void> _showSheet() async {
    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _QuickEntrySheet(),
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
          Scaffold(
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
                  onShowSnack: _showSnack,
                ),
                ThemePage(settings: widget.settings),
              ],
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

/// The quick entry form: an amount and a note, saved with the kit's confirm
/// button. Pops with the amount when saved.
///
/// The KMP sheet's `M3EAmountField` and `M3EInputField` are, in the Flutter
/// kit, Material [TextField]s with the kit's [M3EInputDecoration], whose
/// labels float in the field.
class _QuickEntrySheet extends StatefulWidget {
  const _QuickEntrySheet();

  @override
  State<_QuickEntrySheet> createState() => _QuickEntrySheetState();
}

class _QuickEntrySheetState extends State<_QuickEntrySheet> {
  final TextEditingController _amount = TextEditingController(text: '145.00');
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    // Above the keyboard and the system navigation bar.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Quick Entry Sheet',
                style: typography.sectionTitle.copyWith(color: cs.onSurface),
              ),
              const SizedBox(height: 4),
              // The KMP sheet's subtitle also names its adaptive scrim,
              // which Material's sheet does not have.
              Text(
                '28dp top corners & IME-safe padding.',
                style: typography.body.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                // No colour: the field colours its text, and dims it
                // when disabled.
                style: typography.amountInput,
                decoration: M3EInputDecoration.amount(
                  context,
                  labelText: 'Amount',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _note,
                style: typography.body,
                decoration: M3EInputDecoration.standard(
                  context,
                  labelText: 'Note',
                  hintText: 'e.g. Fuel or supplies',
                ),
              ),
              const SizedBox(height: 18),
              M3EConfirmButton(
                label: 'Save Entry',
                onPressed: () => Navigator.of(context).pop(_amount.text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
