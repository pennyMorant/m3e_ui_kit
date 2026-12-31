import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../controls/m3e_press_shape.dart';
import '../platform/m3e_haptics.dart';
import '../platform/m3e_large_text.dart';
import '../platform/m3e_strings.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';

/// A card for content that failed to load, with a retry button: the KMP
/// kit's `M3EErrorStateCard`. As wide as it may be, and as high as its
/// content, as the KMP card; to stand for a whole page, centre it with a
/// margin of your own.
///
/// The card is laid out as `M3EEmptyStateCard`: on `tintedCardColor` with the
/// card radius and 24dp of padding, a 52dp `errorContainer` circle with a
/// 24dp `onErrorContainer` [icon], 14dp, the optional [title], 6dp, the
/// [message], and 16dp above a tonal pill retry button, which plays a light
/// haptic.
class M3EErrorStateCard extends StatelessWidget {
  /// Creates an error card with a retry button.
  const M3EErrorStateCard({
    super.key,
    this.title,
    required this.message,
    this.retryLabel,
    required this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.retryIcon,
  });

  /// The card's title, in the [M3ETypography.cardTitle] style; none when null
  /// or empty.
  final String? title;

  /// What went wrong, centred, in the [M3ETypography.body] style.
  final String message;

  /// The retry button's label: "Retry" when null, the default, or in
  /// Chinese "重试" / "重試" (the app's language picks it; pass the app's own
  /// translation for others), as the KMP card's.
  final String? retryLabel;

  /// Called when the retry button is pressed, after a light haptic, as the
  /// kit's other buttons play.
  final VoidCallback onRetry;

  /// The icon in the circle. Defaults to [Icons.error_outline_rounded].
  final IconData icon;

  /// An 18dp icon before the retry button's label, such as
  /// [Icons.refresh_rounded]; none when null. Decorative.
  final IconData? retryIcon;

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
                  color: cs.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: cs.onErrorContainer),
              ),
              const SizedBox(height: 14),
              if (title != null && title!.isNotEmpty) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: typography.cardTitle.copyWith(color: cs.onSurface),
                ),
                const SizedBox(height: 6),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: typography.body.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              // ButtonDefaults.shapes(): round, 8dp while pressed.
              M3EPressShape(
                pressedShape: m3eSmallPressedShape,
                builder: (context, states, shape) => FilledButton.tonal(
                  statesController: states,
                  style: FilledButton.styleFrom(
                    // Compose's ButtonDefaults.ContentPadding, which, unlike
                    // Flutter's, keeps its size at large text sizes.
                    // With an icon, ButtonWithIconContentPadding.
                    padding: EdgeInsetsDirectional.fromSTEB(
                      retryIcon == null ? 24 : 16,
                      8,
                      24,
                      8,
                    ),
                    shape: shape,
                    animationDuration: Duration.zero,
                    textStyle: typography.actionLabel,
                  ),
                  onPressed: () {
                    M3EHaptics.lightImpact();
                    onRetry();
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      if (retryIcon != null) Icon(retryIcon, size: 18),
                      Flexible(
                        child: Text(retryLabel ?? M3EString.retry.of(context)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A smaller error card for one section of a page, inline with the rest.
///
/// Its retry button is styled as [M3EErrorStateCard]'s: a tonal pill (`onSecondaryContainer` on `secondaryContainer`,
/// above 4.5:1) with an `actionLabel` label.
class M3EInlineErrorCard extends StatelessWidget {
  /// Creates an inline error card with a retry button.
  const M3EInlineErrorCard({
    super.key,
    required this.message,
    this.retryLabel,
    required this.onRetry,
  });

  /// What went wrong, between the error icon and the retry button.
  final String message;

  /// The retry button's label: "Retry" when null, the default, or in
  /// Chinese "重试" / "重試", as [M3EErrorStateCard.retryLabel].
  final String? retryLabel;

  /// Called when the retry button is pressed, after a light haptic, as the
  /// kit's other buttons play.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.errorContainer.withValues(alpha: 0.45),
        borderRadius: M3ERadius.cardBorder,
      ),
      // As Compose's Row: the icon and the gaps first, then the button, at
      // most as wide as what they leave, then the message in the rest. A
      // Flutter Row gives the button all it asks for, and overflows when a
      // long label at a large text size asks for more than the row.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final text = [
            Icon(Icons.error_outline_rounded, color: cs.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: context.m3eTypography.body.copyWith(color: cs.onSurface),
              ),
            ),
          ];
          final button = ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.max(0, constraints.maxWidth - _iconSize - 20),
            ),
            // ButtonDefaults.shapes(): round, 8dp while pressed.
            child: M3EPressShape(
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
                  textStyle: context.m3eTypography.actionLabel,
                ),
                onPressed: () {
                  M3EHaptics.lightImpact();
                  onRetry();
                },
                child: Text(retryLabel ?? M3EString.retry.of(context)),
              ),
            ),
          );
          return m3eStacksForLargeText(context)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: text,
                    ),
                    button,
                  ],
                )
              : Row(children: [...text, const SizedBox(width: 8), button]);
        },
      ),
    );
  }

  /// The error icon's size: Flutter's and Compose's default icon size.
  static const double _iconSize = 24;
}
