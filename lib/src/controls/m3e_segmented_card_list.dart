import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_primitives.dart';
import '../theme/m3e_typography.dart';

/// M3 Expressive segmented card list with optional section header.
/// Automatically skips empty `SizedBox.shrink()` children so dynamic visibility
/// keeps top/bottom corner radii intact.
class M3ESegmentedCardList extends StatelessWidget {
  const M3ESegmentedCardList({
    super.key,
    required this.children,
    this.title,
    this.backgroundColor,
  });

  final List<Widget> children;
  final String? title;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final cardColor =
        backgroundColor ?? theme.cardTheme.color ?? cs.surfaceContainerLow;
    final visibleChildren = children.where(_isVisibleChild).toList();
    if (visibleChildren.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
            child: Text(
              title!,
              style: context.m3eTypography.label.copyWith(color: cs.primary),
            ),
          ),
        for (var i = 0; i < visibleChildren.length; i++) ...[
          if (i > 0) const SizedBox(height: M3EShape.gap),
          Material(
            color: cardColor,
            borderRadius: M3EShape.segmentedListRadius(
              i,
              visibleChildren.length,
            ),
            clipBehavior: Clip.antiAlias,
            child: visibleChildren[i],
          ),
        ],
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
