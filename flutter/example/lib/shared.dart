import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// The sample's three destinations, in the floating bar and in the Kit
/// page's standard bar, as the KMP sample's `sampleDestinations`.
const List<M3ENavDestination> sampleDestinations = [
  M3ENavDestination(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    label: 'Overview',
  ),
  M3ENavDestination(
    icon: Icons.widgets_outlined,
    selectedIcon: Icons.widgets_rounded,
    label: 'Kit',
  ),
  M3ENavDestination(
    icon: Icons.category_outlined,
    selectedIcon: Icons.category_rounded,
    label: 'Catalog',
  ),
  M3ENavDestination(
    icon: Icons.palette_outlined,
    selectedIcon: Icons.palette_rounded,
    label: 'Theme',
  ),
];

/// What the Theme page changes and the whole app reads: the KMP sample's
/// `themeMode`, `useDynamicColor`, `seedColor` and `hapticsEnabled`.
class SampleSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _useDynamicColor = true;
  Color _seedColor = M3ETheme.defaultSeedColor;

  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    notifyListeners();
  }

  bool get useDynamicColor => _useDynamicColor;
  set useDynamicColor(bool value) {
    if (value == _useDynamicColor) return;
    _useDynamicColor = value;
    notifyListeners();
  }

  Color get seedColor => _seedColor;
  set seedColor(Color value) {
    if (value == _seedColor) return;
    _seedColor = value;
    notifyListeners();
  }

  /// The kit's global haptics switch, [M3EHaptics.enabled].
  bool get hapticsEnabled => M3EHaptics.enabled;
  set hapticsEnabled(bool value) {
    if (value == M3EHaptics.enabled) return;
    M3EHaptics.enabled = value;
    notifyListeners();
  }
}

/// A tab's scrolling list, as the KMP sample's `LazyColumn`s: [children]
/// [spacing] apart, padded so the last one clears the floating bar (64dp,
/// 16dp up) and, with 3-button navigation, the system bar under it.
class SampleTabList extends StatelessWidget {
  const SampleTabList({
    super.key,
    required this.spacing,
    required this.children,
  });

  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        112 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: children.length,
      separatorBuilder: (context, index) => SizedBox(height: spacing),
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// A section of a tab: a `sectionTitle` heading [gap] above [child].
class SampleSection extends StatelessWidget {
  const SampleSection({
    super.key,
    required this.title,
    required this.gap,
    required this.child,
  });

  final String title;
  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: context.m3eTypography.sectionTitle.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        SizedBox(height: gap),
        child,
      ],
    );
  }
}
