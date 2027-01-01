import 'package:flutter/rendering.dart' show OrdinalSortKey;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_figures.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_typography.dart';
import 'm3e_icon_badge.dart';
import 'm3e_pressable_card.dart';
import 'm3e_primitives.dart';

/// The accent of an [M3EStatBentoCard]: the color of its icon badge, as the
/// KMP kit's `M3EMetricTone`.
enum M3EMetricTone {
  /// The scheme's primary.
  primary,

  /// The scheme's tertiary, for a good figure.
  positive,

  /// The scheme's secondary.
  secondary,

  /// The scheme's onSurfaceVariant: no accent, for a figure that is neither
  /// good nor bad.
  neutral,
}

/// Bento metric card, as the KMP kit's `M3EStatBentoCard`: an icon badge in
/// the [tone]'s color with an optional trend chip at the other end, then
/// [label], then [value].
///
/// A `tintedCardColor` card with the kit's card corners and 16dp of padding.
/// The badge is an [M3EIconBadge]; 14dp below it [label] is in the
/// `supportingLabel` style and onSurfaceVariant, and 4dp below that [value]
/// is an [M3ECurrencyText] in the `supportingMetric` style and onSurface, so
/// it dims its cents and shrinks to fit.
///
/// It is pressable only when given [onPressed], as an [M3EPressableCard]:
/// it shrinks a little while pressed, and a tap plays a selection haptic.
/// Then assistive tech reads it as one tappable node; without [onPressed]
/// it is a plain surface whose texts are read one by one, with nothing to
/// tap, as KMP's `Surface`.
///
/// Assistive tech reads [label], then [value], then the trend, though the
/// chip is drawn above them: with [onPressed] as one tappable node whose
/// label has them in that order, without it as three nodes, the chip last.
class M3EStatBentoCard extends StatelessWidget {
  /// Creates a card for one figure.
  const M3EStatBentoCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tone = M3EMetricTone.primary,
    this.trendLabel,
    this.isNegativeTrend = false,
    this.onPressed,
  });

  /// The caption above [value].
  final String label;

  /// The figure, already formatted.
  final String value;

  /// The badge's icon; decorative.
  final IconData icon;

  /// The badge's color. Defaults to [M3EMetricTone.primary].
  final M3EMetricTone tone;

  /// The trend chip's text, such as "+4%", or null (or blank) for no chip.
  final String? trendLabel;

  /// Whether the trend is bad: the chip is then the scheme's
  /// [M3EColorSchemeX.negativeAccent] instead of tertiary. Defaults to
  /// false.
  final bool isNegativeTrend;

  /// Called when the card is tapped, after a selection haptic, as
  /// [M3EPressableCard.onPressed]; KMP's `onClick`. When null, the card does
  /// not react to taps.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final typography = context.m3eTypography;
    final trend = trendLabel;

    // Without onPressed the card's texts are nodes of their own, which a
    // screen reader visits top to bottom unless they are keyed: these keys,
    // KMP's traversalIndex on the trend, put the trend, drawn on top, after
    // the label and figure. A pressable card merges its texts in the order
    // they are built, which is that order already, and takes no keys: they
    // would be the card's own.
    Widget inReadingOrder(double order, Widget child) => this.onPressed == null
        ? Semantics(sortKey: OrdinalSortKey(order), child: child)
        : child;

    final content = Padding(
      padding: const EdgeInsets.all(16),
      // Built in reading order, the label and figure and then the trend, and
      // laid out from the last up, so that the badge and trend chip are on
      // top: KMP's LastChildOnTop. The children sit at the top of any room
      // the card is given, as they would laid out down.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        verticalDirection: VerticalDirection.up,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              inReadingOrder(
                0,
                Text(
                  label,
                  style: typography.supportingLabel.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              inReadingOrder(
                1,
                M3ECurrencyText(
                  formatted: value,
                  style: typography.supportingMetric,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // A trend too long for its place beside the badge, as with large
          // text, goes under it whole.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                M3EIconBadge(icon, iconColor: _accent(cs, tone)),
                if (trend != null && trend.trim().isNotEmpty)
                  inReadingOrder(
                    2,
                    _TrendChip(trend, isNegative: isNegativeTrend),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    final onPressed = this.onPressed;
    if (onPressed != null) {
      return M3EPressableCard(
        onPressed: onPressed,
        color: cs.tintedCardColor,
        child: content,
      );
    }
    // KMP's Surface: a traversal group whose texts stay nodes of their own.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Material(
        color: cs.tintedCardColor,
        shape: RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}

/// KMP's `M3EMetricTileStyle.accent`.
Color _accent(ColorScheme cs, M3EMetricTone tone) => switch (tone) {
  M3EMetricTone.primary => cs.primary,
  M3EMetricTone.positive => cs.tertiary,
  M3EMetricTone.secondary => cs.secondary,
  M3EMetricTone.neutral => cs.onSurfaceVariant,
};

/// The trend pill: [label] in the trend color on a wash of it, 8dp by 3dp
/// of padding, fully round.
class _TrendChip extends StatelessWidget {
  const _TrendChip(this.label, {required this.isNegative});

  final String label;
  final bool isNegative;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final trend = isNegative ? cs.negativeAccent : cs.tertiary;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: _trendChipContainer(cs, trend),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          m3eIsolatedFigure(context, label),
          style: context.m3eTypography.chipLabel.copyWith(color: trend),
        ),
      ),
    );
  }
}

/// The trend chip's container, as the KMP kit's `trendChipContainer`: a
/// wash of [trend] over the card, 12% in a light scheme and 18% in a dark
/// one, light enough that the chip's label, in [trend] itself, keeps WCAG
/// AA's 4.5:1.
///
/// Computed as Compose computes it (`copy(alpha)` then `compositeOver`):
/// the alpha in 8 bits, and the result packed back into 8-bit sRGB.
Color _trendChipContainer(ColorScheme cs, Color trend) {
  final alpha = ((cs.isLight ? 0.12 : 0.18) * 255 + 0.5).floor();
  final blended = Color.alphaBlend(trend.withAlpha(alpha), cs.tintedCardColor);
  return Color(blended.toARGB32());
}
