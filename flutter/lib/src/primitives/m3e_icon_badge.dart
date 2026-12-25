import 'package:material_ui/material_ui.dart';

/// A 38dp soft rounded icon badge that inherits the enclosing [IconTheme] so
/// enabled, disabled, selected, and error colors remain consistent.
class M3EIconBadge extends StatelessWidget {
  /// Creates a badge showing [icon].
  const M3EIconBadge(
    this.icon, {
    super.key,
    this.size = 38,
    this.iconSize = 22,
    this.radius = 12,
    this.backgroundColor,
    this.iconColor,
    this.semanticLabel,
  });

  /// The icon, centred in the badge.
  final IconData icon;

  /// The badge's width and height, in logical pixels. Defaults to 38.
  final double size;

  /// The icon's size, in logical pixels. Defaults to 22.
  final double iconSize;

  /// The badge's corner radius, in logical pixels. Defaults to 12.
  final double radius;

  /// The badge's fill; the icon's color at 9% alpha when null.
  final Color? backgroundColor;

  /// The icon's color; the enclosing [IconTheme]'s when null.
  final Color? iconColor;

  /// What the icon is called to assistive tech, as the KMP badge's
  /// `contentDescription`; when null, the badge is decorative and says
  /// nothing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    // IconTheme.of always has a colour (it falls back to IconThemeData's).
    final resolvedIconColor = iconColor ?? IconTheme.of(context).color!;
    final bg = backgroundColor ?? resolvedIconColor.withValues(alpha: 0.09);
    final glyph = Icon(
      icon,
      size: iconSize,
      color: iconColor,
      semanticLabel: semanticLabel,
    );

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: semanticLabel == null
          ? glyph
          // An image, as Compose's Icon with a contentDescription
          // (Role.Image, Icon.kt).
          : Semantics(image: true, child: glyph),
    );
  }
}
