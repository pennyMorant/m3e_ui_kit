import 'package:material_ui/material_ui.dart';

import '../controls/m3e_press_shape.dart';
import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// M3 Expressive empty-state card with an optional action, as the KMP kit's
/// `M3EEmptyStateCard`.
///
/// A full-width card on `tintedCardColor` with the card radius and 24dp of
/// padding holds, centred: a 52dp `secondaryContainer` circle with a 24dp
/// [icon], 14dp, the [title], 6dp, the [subtitle], and 16dp above a tonal
/// pill button for the action, which plays a light haptic.
class M3EEmptyStateCard extends StatelessWidget {
  /// Creates an empty-state card titled [title].
  ///
  /// The action button shows only when both [actionLabel] and [onAction] are
  /// given.
  const M3EEmptyStateCard({
    super.key,
    this.icon = Icons.inbox_rounded,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.badgeColor,
    this.badgeIconColor,
  });

  /// The icon in the circle. Defaults to [Icons.inbox_rounded].
  final IconData icon;

  /// The card's title, in the [M3ETypography.cardTitle] style.
  final String title;

  /// A line or more under [title], in the [M3ETypography.body] style; none
  /// when null or empty.
  final String? subtitle;

  /// The action button's label; no button when null.
  final String? actionLabel;

  /// Called when the action button is pressed, after a light haptic, as the
  /// kit's other buttons play; no button when null.
  final VoidCallback? onAction;

  /// The circle's color; `secondaryContainer` when null.
  final Color? badgeColor;

  /// The icon's color; `onSecondaryContainer` when null.
  final Color? badgeIconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: cs.tintedCardColor,
        shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: badgeColor ?? cs.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: badgeIconColor ?? cs.onSecondaryContainer,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: typography.cardTitle.copyWith(color: cs.onSurface),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: typography.body.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                // ButtonDefaults.shapes(): round, 8dp while pressed.
                M3EPressShape(
                  pressedShape: m3eSmallPressedShape,
                  builder: (context, states, shape) => FilledButton.tonal(
                    statesController: states,
                    style: FilledButton.styleFrom(
                      // Compose's ButtonDefaults.ContentPadding, which, unlike
                      // Flutter's, keeps its size at large text sizes.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      shape: shape,
                      animationDuration: Duration.zero,
                      textStyle: typography.actionLabel,
                    ),
                    onPressed: () {
                      M3EHaptics.lightImpact();
                      onAction!();
                    },
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
