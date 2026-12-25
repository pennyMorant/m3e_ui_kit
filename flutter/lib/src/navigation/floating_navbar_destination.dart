import 'package:flutter/widgets.dart';

/// A single destination rendered inside `ExpressiveFloatingNavBar`.
class ExpressiveNavBarDestination {
  /// Creates a destination; [selectedIcon] defaults to [icon].
  const ExpressiveNavBarDestination({
    required this.icon,
    IconData? selectedIcon,
    required this.label,
    this.tooltip,
  }) : selectedIcon = selectedIcon ?? icon;

  /// The icon while the destination is not current.
  ///
  /// When [selectedIcon] is the same icon, the bar animates the icon's fill
  /// and weight instead of swapping icons, which shows with a variable icon
  /// font such as Material Symbols.
  final IconData icon;

  /// The icon while the destination is current; [icon] when none is given,
  /// as the KMP kit's `M3ENavDestination`.
  final IconData selectedIcon;

  /// The destination's name: shown beside the icon while the destination is
  /// current, and read by screen readers.
  final String label;

  /// The tooltip a long press shows; [label] when null.
  final String? tooltip;
}
