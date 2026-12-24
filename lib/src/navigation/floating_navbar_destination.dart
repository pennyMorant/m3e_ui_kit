import 'package:flutter/widgets.dart';

/// A single destination rendered inside [ExpressiveFloatingNavBar].
class ExpressiveNavBarDestination {
  const ExpressiveNavBarDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.tooltip,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String? tooltip;
}
