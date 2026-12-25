import 'package:material_ui/material_ui.dart';

/// Visual and behavioral configuration for `ExpressiveFloatingNavBar`.
class ExpressiveNavBarStyle {
  /// Creates a style; every argument has a default.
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
    this.dragScale = 1.02,
    this.snapDuration = const Duration(milliseconds: 220),
    this.enableDrag = true,
    this.enableHaptics = true,
    this.showSelectedLabel = true,
  });

  /// The bar's fill; the scheme's surfaceContainer when null.
  final Color? backgroundColor;

  /// The fill of the pill behind the current destination; the scheme's
  /// secondaryContainer when null.
  final Color? indicatorColor;

  /// The icon and label color of the highlighted destination (the current
  /// one, or the one under the indicator while it is dragged); the scheme's
  /// onSecondaryContainer when null.
  final Color? selectedForegroundColor;

  /// The icon and label color of the other destinations; the scheme's
  /// onSurfaceVariant when null.
  final Color? unselectedForegroundColor;

  /// The color of the bar's shadow; the scheme's shadow at 20% alpha (45% in
  /// dark schemes) when null.
  final Color? shadowColor;

  /// The labels' text style, whose color the bar sets; the kit's
  /// `M3ETypography.segmentLabel` when null.
  final TextStyle? labelStyle;

  /// The bar's elevation, which sets the size of its shadow. Defaults to 6.
  final double elevation;

  /// The bar's minimum height in logical pixels, [padding] included.
  /// Defaults to 64.
  final double minHeight;

  /// The space between the bar's edge and its destinations. Defaults to 8
  /// logical pixels on every side.
  final EdgeInsetsGeometry padding;

  /// The horizontal space between two destinations, in logical pixels.
  /// Defaults to 4.
  final double itemSpacing;

  /// The size of the destinations' icons, in logical pixels. Defaults to 22.
  final double iconSize;

  /// The widest the current destination's label gets, in logical pixels; a
  /// longer label ends in an ellipsis. Defaults to 120.
  final double maxLabelWidth;

  /// How much the indicator grows while it is dragged: the scale it has
  /// while held still. It stretches wider and flatter the faster it moves.
  /// Defaults to 1.02, the KMP kit's `M3EShellNavBar`'s.
  final double dragScale;

  /// How long a destination's label and padding take to expand or collapse.
  /// Defaults to 220 milliseconds.
  final Duration snapDuration;

  /// Whether the indicator can be dragged across the destinations, selecting
  /// the one it is released over. When false, only taps select. Defaults to
  /// true.
  final bool enableDrag;

  /// Whether the bar plays a selection haptic when a tap selects a
  /// destination and when a drag starts or moves onto another one, and the
  /// long-press feedback of its tooltips. Defaults to true.
  ///
  /// The bar's haptics also follow `M3EHaptics.enabled`.
  final bool enableHaptics;

  /// Whether the current destination shows its label beside its icon. When
  /// false, every destination shows its icon alone. Defaults to true.
  final bool showSelectedLabel;
}
