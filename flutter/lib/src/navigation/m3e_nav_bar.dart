import 'package:material_ui/material_ui.dart';

import 'expressive_floating_navbar.dart';
import 'floating_navbar_destination.dart';
import 'floating_navbar_style.dart';

/// Which bottom navigation bar [M3ENavBar] shows.
enum M3ENavBarVariant {
  /// The kit's own floating capsule ([ExpressiveFloatingNavBar]) with a
  /// draggable indicator pill.
  floating,

  /// The official Material component ([NavigationBar]), with its standard
  /// look and behavior.
  standard,
}

/// Bottom navigation that shows either the kit's floating bar or the official
/// Material navigation bar for the same destinations. The app picks one with
/// [variant].
///
/// The two are placed differently:
/// - [M3ENavBarVariant.standard] spans the full width and pads itself for the
///   bottom system inset. Put it in [Scaffold.bottomNavigationBar].
/// - [M3ENavBarVariant.floating] floats over the content. Place it yourself,
///   for example at the bottom of a [Stack], inside a [SafeArea].
class M3ENavBar extends StatelessWidget {
  const M3ENavBar({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    this.variant = M3ENavBarVariant.floating,
    this.floatingStyle = const ExpressiveNavBarStyle(),
    this.onPreviewIndexChanged,
  });

  final int currentIndex;
  final List<ExpressiveNavBarDestination> destinations;
  final ValueChanged<int> onDestinationSelected;
  final M3ENavBarVariant variant;

  /// Look of the floating bar. The standard bar follows the theme's
  /// [NavigationBarThemeData] instead.
  final ExpressiveNavBarStyle floatingStyle;

  /// Floating bar only: the destination under the pill while dragging, and
  /// `null` when the drag ends.
  final ValueChanged<int?>? onPreviewIndexChanged;

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case M3ENavBarVariant.floating:
        return ExpressiveFloatingNavBar(
          currentIndex: currentIndex,
          destinations: destinations,
          onDestinationSelected: onDestinationSelected,
          onPreviewIndexChanged: onPreviewIndexChanged,
          style: floatingStyle,
        );
      case M3ENavBarVariant.standard:
        return NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: [
            for (final destination in destinations)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
                tooltip: destination.tooltip,
              ),
          ],
        );
    }
  }
}
