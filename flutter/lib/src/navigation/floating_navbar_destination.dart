import 'package:flutter/widgets.dart';

/// A single destination rendered inside [ExpressiveFloatingNavBar].
class ExpressiveNavBarDestination {
  const ExpressiveNavBarDestination({
    required this.icon,
    IconData? selectedIcon,
    required this.label,
    this.tooltip,
  }) : selectedIcon = selectedIcon ?? icon;

  final IconData icon;

  /// The icon while the destination is current; [icon] when none is given,
  /// as the KMP kit's `M3ENavDestination`.
  final IconData selectedIcon;
  final String label;
  final String? tooltip;
}
