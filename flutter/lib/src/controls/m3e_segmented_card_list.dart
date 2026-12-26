import 'package:material_ui/material_ui.dart';

import '../theme/m3e_colors.dart';
import '../theme/m3e_typography.dart';

/// M3 Expressive segmented card list with an optional section header, the
/// counterpart of the KMP kit's `M3ESegmentedCardList`.
///
/// As there, the items stack [gap] apart (3dp) inside one clip of
/// [outerCornerRadius] (28dp), each full width on [backgroundColor]
/// (`tintedCardColor` by default): the list's outer corners are round, the
/// corners between items square, and no divider lines are drawn.
///
/// Children that are an empty `SizedBox.shrink()` are skipped, so dynamic
/// visibility keeps the round corners on the visible ends.
class M3ESegmentedCardList extends StatelessWidget {
  /// Creates a segmented card list of [children].
  const M3ESegmentedCardList({
    super.key,
    required this.children,
    this.title,
    this.backgroundColor,
    this.gap = 3,
    this.outerCornerRadius = 28,
  });

  /// The items, top to bottom.
  ///
  /// When every one is an empty `SizedBox.shrink()`, the list and its
  /// [title] show nothing.
  final List<Widget> children;

  /// A section header above the list, in the [M3ETypography.label] style in
  /// the scheme's primary; none when null or empty.
  final String? title;

  /// Each item's color; the color scheme's `tintedCardColor` when null.
  final Color? backgroundColor;

  /// Space between two items.
  final double gap;

  /// Radius of the list's outer corners.
  final double outerCornerRadius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final segmentColor = backgroundColor ?? cs.tintedCardColor;
    final visibleChildren = children.where(_isVisibleChild).toList();
    if (visibleChildren.isEmpty) return const SizedBox.shrink();

    final list = ClipRRect(
      borderRadius: BorderRadius.circular(outerCornerRadius),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          // A Surface each in the KMP kit: rectangular, clipped to itself.
          for (final child in visibleChildren)
            Material(
              color: segmentColor,
              clipBehavior: Clip.hardEdge,
              child: child,
            ),
        ],
      ),
    );

    if (title == null || title!.isEmpty) return list;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
          // A heading, as a form card's title.
          child: Semantics(
            header: true,
            child: Text(
              title!,
              style: context.m3eTypography.label.copyWith(color: cs.primary),
            ),
          ),
        ),
        list,
      ],
    );
  }

  bool _isVisibleChild(Widget widget) {
    return widget is! SizedBox ||
        widget.width != 0 ||
        widget.height != 0 ||
        widget.child != null;
  }
}
