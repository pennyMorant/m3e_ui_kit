import 'package:material_ui/material_ui.dart';

/// Visual and behavioral configuration for [ExpressiveFloatingNavBar].
class ExpressiveNavBarStyle {
  const ExpressiveNavBarStyle({
    this.backgroundColor,
    this.indicatorColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.shadowColor,
    this.labelStyle,
    this.elevation = 6,
    this.minHeight = 64,
    this.padding = const EdgeInsets.all(8),
    this.itemSpacing = 4,
    this.iconSize = 22,
    this.maxLabelWidth = 120,
    this.dragScale = 1.03,
    this.snapDuration = const Duration(milliseconds: 220),
    this.enableDrag = true,
    this.enableHaptics = true,
    this.showSelectedLabel = true,
  });

  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? selectedForegroundColor;
  final Color? unselectedForegroundColor;
  final Color? shadowColor;
  final TextStyle? labelStyle;
  final double elevation;
  final double minHeight;
  final EdgeInsetsGeometry padding;
  final double itemSpacing;
  final double iconSize;
  final double maxLabelWidth;
  final double dragScale;

  /// How long a destination's label and padding take to expand or collapse.
  final Duration snapDuration;
  final bool enableDrag;
  final bool enableHaptics;
  final bool showSelectedLabel;
}
