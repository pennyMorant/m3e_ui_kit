import 'package:material_ui/material_ui.dart';

import 'expressive_floating_navbar.dart';
import 'floating_navbar_destination.dart';
import 'floating_navbar_style.dart';
import 'm3e_short_navigation_bar.dart';

/// Which bottom navigation bar [M3ENavBar] shows.
enum M3ENavBarVariant {
  /// The kit's own floating capsule ([ExpressiveFloatingNavBar]) with a
  /// draggable indicator pill.
  floating,

  /// The official Material 3 Expressive bar ([M3EShortNavigationBar], a port
  /// of Compose's `ShortNavigationBar`), with its standard look and behavior.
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
  /// Creates a bottom navigation bar for [destinations].
  const M3ENavBar({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onDestinationSelected,
    this.variant = M3ENavBarVariant.floating,
    this.floatingStyle = const ExpressiveNavBarStyle(),
    this.onPreviewIndexChanged,
  });

  /// The index of the current destination in [destinations].
  final int currentIndex;

  /// The destinations, from the start side. Both bars show their icons,
  /// selected icons, labels and tooltips.
  final List<ExpressiveNavBarDestination> destinations;

  /// Called with the index of the destination the user picks.
  ///
  /// The floating bar never calls it with [currentIndex]; the standard bar
  /// calls it for every tap, on the current destination too. Neither changes
  /// its own selection: rebuild it with the new [currentIndex].
  final ValueChanged<int> onDestinationSelected;

  /// Which bar shows. Defaults to [M3ENavBarVariant.floating].
  final M3ENavBarVariant variant;

  /// Look of the floating bar. The standard bar uses Compose's
  /// `ShortNavigationBar` defaults from the theme's [ColorScheme] and
  /// [TextTheme] instead.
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
        return M3EShortNavigationBar(
          children: [
            for (final (index, destination) in destinations.indexed)
              M3EShortNavigationBarItem(
                selected: index == currentIndex,
                onTap: () => onDestinationSelected(index),
                // No semantic label: the item's label names it.
                icon: Icon(
                  index == currentIndex
                      ? destination.selectedIcon
                      : destination.icon,
                ),
                label: Text(destination.label),
                tooltip: destination.tooltip,
              ),
          ],
        );
    }
  }
}
