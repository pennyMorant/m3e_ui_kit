import 'package:flutter/services.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the system bars, as the KMP sample's enableEdgeToEdge().
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await M3EDynamicColor.load();
  runApp(const ExampleApp());
}

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  bool _useDynamicColor = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'm3e_ui_kit',
      theme: M3ETheme.light(useDynamicColor: _useDynamicColor),
      darkTheme: M3ETheme.dark(useDynamicColor: _useDynamicColor),
      home: HomePage(
        useDynamicColor: _useDynamicColor,
        onUseDynamicColorChanged: (value) =>
            setState(() => _useDynamicColor = value),
      ),
    );
  }
}

/// The two pages, switched by the kit's standard (official Material 3
/// Expressive) navigation bar.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.useDynamicColor,
    required this.onUseDynamicColorChanged,
  });

  final bool useDynamicColor;
  final ValueChanged<bool> onUseDynamicColorChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  static const _destinations = [
    ExpressiveNavBarDestination(
      icon: Icons.palette_outlined,
      selectedIcon: Icons.palette,
      label: 'Colours',
    ),
    ExpressiveNavBarDestination(
      icon: Icons.widgets_outlined,
      selectedIcon: Icons.widgets,
      label: 'Components',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('m3e_ui_kit')),
      body: _index == 0
          ? ColorsPage(
              useDynamicColor: widget.useDynamicColor,
              onUseDynamicColorChanged: widget.onUseDynamicColorChanged,
            )
          : const ComponentsPage(),
      bottomNavigationBar: M3ENavBar(
        variant: M3ENavBarVariant.standard,
        currentIndex: _index,
        destinations: _destinations,
        onDestinationSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({
    super.key,
    required this.useDynamicColor,
    required this.onUseDynamicColorChanged,
  });

  final bool useDynamicColor;
  final ValueChanged<bool> onUseDynamicColorChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final available = M3EDynamicColor.of(cs.brightness) != null;
    final roles = <(String, Color, Color)>[
      ('primary', cs.primary, cs.onPrimary),
      ('primaryContainer', cs.primaryContainer, cs.onPrimaryContainer),
      ('primaryFixed', cs.primaryFixed, cs.onPrimaryFixed),
      ('secondary', cs.secondary, cs.onSecondary),
      ('secondaryContainer', cs.secondaryContainer, cs.onSecondaryContainer),
      ('tertiary', cs.tertiary, cs.onTertiary),
      ('tertiaryContainer', cs.tertiaryContainer, cs.onTertiaryContainer),
      ('error', cs.error, cs.onError),
      ('surface', cs.surface, cs.onSurface),
      ('surfaceContainer', cs.surfaceContainer, cs.onSurface),
      ('surfaceContainerHighest', cs.surfaceContainerHighest, cs.onSurface),
      ('inverseSurface', cs.inverseSurface, cs.onInverseSurface),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          title: const Text('Dynamic colour'),
          subtitle: Text(
            available
                ? 'From the wallpaper, as Compose reads it'
                : 'Not available here: using the seed colour',
          ),
          value: useDynamicColor && available,
          onChanged: available ? onUseDynamicColorChanged : null,
        ),
        const SizedBox(height: 8),
        for (final (name, background, foreground) in roles)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '$name  #${background.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}',
              style: TextStyle(color: foreground),
            ),
          ),
      ],
    );
  }
}

/// The kit's Material 3 Expressive components, with the FAB menu over the
/// content at the bottom end, as the KMP sample places it
/// (`Modifier.align(Alignment.BottomEnd)`).
class ComponentsPage extends StatefulWidget {
  const ComponentsPage({super.key});

  @override
  State<ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<ComponentsPage> {
  double _progress = 0.62;
  bool _fabExpanded = false;
  String _lastAction = 'None yet';

  void _act(String action) {
    setState(() {
      _fabExpanded = false;
      _lastAction = action;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: [
            Text('Badges', style: text.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              children: [
                M3EScallopedBadge(
                  size: 72,
                  color: cs.primaryContainer,
                  child: Icon(Icons.savings, color: cs.onPrimaryContainer),
                ),
                M3EScallopedBadge(
                  size: 72,
                  color: cs.tertiaryContainer,
                  shape: MaterialShapes.clover4Leaf,
                  child: Icon(Icons.star, color: cs.onTertiaryContainer),
                ),
                M3EScallopedBadge(
                  size: 72,
                  color: cs.secondaryContainer,
                  shape: MaterialShapes.sunny,
                  child: Icon(Icons.bolt, color: cs.onSecondaryContainer),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Progress', style: text.titleMedium),
            const SizedBox(height: 12),
            M3EGappedLinearProgress(value: _progress),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: () =>
                  setState(() => _progress = _progress > 0.5 ? 0.18 : 0.86),
              child: const Text('Animate progress'),
            ),
            const SizedBox(height: 24),
            Text('Haptics', style: text.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, play) in [
                  ('Selection', M3EHaptics.selectionClick),
                  ('Light', M3EHaptics.lightImpact),
                  ('Medium', M3EHaptics.mediumImpact),
                  ('Heavy', M3EHaptics.heavyImpact),
                ])
                  OutlinedButton(onPressed: play, child: Text(label)),
              ],
            ),
            const SizedBox(height: 24),
            Text('Last FAB menu action: $_lastAction', style: text.bodyMedium),
          ],
        ),
        // Aligned, not Positioned: the menu gets the page's size as its
        // bounds, so long labels wrap and many items scroll, and it mirrors
        // in right-to-left layouts.
        Align(
          alignment: AlignmentDirectional.bottomEnd,
          child: M3EFloatingFabMenu(
            expanded: _fabExpanded,
            onToggle: () => setState(() => _fabExpanded = !_fabExpanded),
            actions: [
              M3EFabMenuAction(
                label: 'New entry',
                icon: Icons.edit_outlined,
                onTap: () => _act('New entry'),
              ),
              M3EFabMenuAction(
                label: 'Scan receipt',
                icon: Icons.document_scanner_outlined,
                onTap: () => _act('Scan receipt'),
              ),
              M3EFabMenuAction(
                label: 'Transfer',
                icon: Icons.swap_horiz,
                onTap: () => _act('Transfer'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
