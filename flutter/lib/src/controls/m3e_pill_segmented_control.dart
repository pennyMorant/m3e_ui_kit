import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_tokens.g.dart';
import '../theme/m3e_typography.dart';

class M3EPillSegmentItem<T> {
  const M3EPillSegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Connected M3 Expressive pill segmented control.
class M3EPillSegmentedControl<T> extends StatelessWidget {
  const M3EPillSegmentedControl({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.height = 40,
    this.dividerWidth = 3,
    this.selectedRadius,
    this.selectedColor,
    this.unselectedColor,
    this.selectedForegroundColor,
    this.unselectedForegroundColor,
    this.dividerColor,
    this.equalWidth = true,
    this.scrollable = false,
    this.itemMinWidth,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final T value;
  final List<M3EPillSegmentItem<T>> items;
  final ValueChanged<T> onChanged;
  final double height;
  final double dividerWidth;
  final BorderRadius? selectedRadius;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? selectedForegroundColor;
  final Color? unselectedForegroundColor;
  final Color? dividerColor;
  final bool equalWidth;
  final bool scrollable;
  final double? itemMinWidth;
  final EdgeInsetsGeometry itemPadding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selectedBg = selectedColor ?? cs.primary;
    final unselectedBg = unselectedColor ?? cs.insetSurfaceColor;
    final selectedFg = selectedForegroundColor ?? cs.onPrimary;
    final unselectedFg = unselectedForegroundColor ?? cs.onSurfaceVariant;
    final divColor = dividerColor ?? Colors.transparent;
    final activeRadius = selectedRadius ?? BorderRadius.circular(999);

    if (items.isEmpty) return const SizedBox.shrink();

    final useEqualWidth = scrollable ? false : equalWidth;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    final row = Row(
      mainAxisSize: useEqualWidth ? MainAxisSize.max : MainAxisSize.min,
      children: List.generate(items.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Container(
            width: dividerWidth,
            height: double.infinity,
            color: divColor,
          );
        }

        final item = items[index ~/ 2];
        final itemIndex = index ~/ 2;
        final isFirst = itemIndex == 0;
        final isLast = itemIndex == items.length - 1;
        final selected = item.value == value;

        final segment = _SegmentItemWidget(
          selected: selected,
          label: item.label,
          icon: item.icon,
          boundedWidth: useEqualWidth,
          normalRadius: _normalRadiusByPosition(
            isFirst: isFirst,
            isLast: isLast,
          ),
          selectedRadius: activeRadius,
          selectedColor: selectedBg,
          unselectedColor: unselectedBg,
          selectedForegroundColor: selectedFg,
          unselectedForegroundColor: unselectedFg,
          padding: itemPadding,
          disableAnimations: disableAnimations,
          onTap: () {
            if (!selected) {
              M3EHaptics.selectionClick();
            }
            onChanged(item.value);
          },
        );

        if (useEqualWidth) return Expanded(child: segment);
        return ConstrainedBox(
          constraints: BoxConstraints(minWidth: itemMinWidth ?? 0),
          child: segment,
        );
      }),
    );

    return SizedBox(
      height: height,
      child: scrollable
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: row,
            )
          : row,
    );
  }

  BorderRadius _normalRadiusByPosition({
    required bool isFirst,
    required bool isLast,
  }) {
    if (isFirst && isLast) return BorderRadius.circular(999);
    if (isFirst) {
      return const BorderRadius.only(
        topLeft: Radius.circular(999),
        bottomLeft: Radius.circular(999),
        topRight: Radius.circular(6),
        bottomRight: Radius.circular(6),
      );
    }
    if (isLast) {
      return const BorderRadius.only(
        topLeft: Radius.circular(6),
        bottomLeft: Radius.circular(6),
        topRight: Radius.circular(999),
        bottomRight: Radius.circular(999),
      );
    }
    return BorderRadius.circular(6);
  }
}

class _SegmentItemWidget extends StatelessWidget {
  const _SegmentItemWidget({
    required this.selected,
    required this.label,
    required this.icon,
    required this.boundedWidth,
    required this.normalRadius,
    required this.selectedRadius,
    required this.selectedColor,
    required this.unselectedColor,
    required this.selectedForegroundColor,
    required this.unselectedForegroundColor,
    required this.padding,
    required this.disableAnimations,
    required this.onTap,
  });

  final bool selected;
  final String label;
  final IconData? icon;
  final bool boundedWidth;
  final BorderRadius normalRadius;
  final BorderRadius selectedRadius;
  final Color selectedColor;
  final Color unselectedColor;
  final Color selectedForegroundColor;
  final Color unselectedForegroundColor;
  final EdgeInsetsGeometry padding;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = selected ? selectedRadius : normalRadius;
    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.m3eTypography.segmentLabel.copyWith(
        color: selected ? selectedForegroundColor : unselectedForegroundColor,
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: AnimatedContainer(
          duration: disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: M3ETokens.motionSegmentMorphMs),
          curve: M3EEasing.easeOutCubic,
          height: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: selected ? selectedColor : unselectedColor,
            borderRadius: effectiveRadius,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? selectedForegroundColor
                      : unselectedForegroundColor,
                ),
                const SizedBox(width: 5),
              ],
              if (boundedWidth) Flexible(child: labelWidget) else labelWidget,
            ],
          ),
        ),
      ),
    );
  }
}
