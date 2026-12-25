import 'package:material_ui/material_ui.dart';

/// A 38dp soft rounded icon badge that inherits the enclosing [IconTheme] so
/// enabled, disabled, selected, and error colors remain consistent.
class M3EIconBadge extends StatelessWidget {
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

  final IconData icon;
  final double size;
  final double iconSize;
  final double radius;
  final Color? backgroundColor;
  final Color? iconColor;

  /// What the icon is called to assistive tech, as the KMP badge's
  /// `contentDescription`; when null, the badge is decorative and says
  /// nothing.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final resolvedIconColor =
        iconColor ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurfaceVariant;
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
