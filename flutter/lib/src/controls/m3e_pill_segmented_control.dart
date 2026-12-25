import 'dart:math' as math;

import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_touch_target.dart';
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

/// Connected M3 Expressive pill segmented control, the counterpart of the
/// KMP kit's `M3EPillSegmentedControl`.
///
/// As there, tapping an unselected segment plays a selection haptic and calls
/// [onChanged], and tapping the selected one does nothing. Segments have 12dp
/// of horizontal padding, and a [scrollable] control scrolls with the
/// platform's own physics.
///
/// The segments are drawn [height] high (40dp) and, as Compose's
/// `SegmentedButton` (a `Surface(onClick)`, which applies
/// `minimumInteractiveComponentSize()`, SegmentedButton.kt), each keeps a
/// 48dp touch target around it under the theme's
/// [MaterialTapTargetSize.padded]: the control then takes 48dp of height,
/// and a touch in the margin above or below a segment selects it.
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
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 12),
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
    // A full pill is half the height. Larger radii would be scaled down
    // with the 6dp inner corners, squaring them, and would not animate.
    final pill = height / 2;
    final activeRadius = selectedRadius ?? BorderRadius.circular(pill);
    final textDirection = Directionality.of(context);

    if (items.isEmpty) return const SizedBox.shrink();

    final useEqualWidth = scrollable ? false : equalWidth;
    final disableAnimations = m3eReducedMotionOf(context);
    final touchTarget = M3ETouchTarget.minSizeOf(context);

    final row = Row(
      mainAxisSize: useEqualWidth ? MainAxisSize.max : MainAxisSize.min,
      children: List.generate(items.length * 2 - 1, (index) {
        if (index.isOdd) {
          return Container(
            width: dividerWidth,
            height: height,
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
            pill: pill,
          ).resolve(textDirection),
          selectedRadius: activeRadius,
          selectedColor: selectedBg,
          unselectedColor: unselectedBg,
          selectedForegroundColor: selectedFg,
          unselectedForegroundColor: unselectedFg,
          padding: itemPadding,
          height: height,
          touchTarget: touchTarget,
          disableAnimations: disableAnimations,
          onTap: () {
            if (selected) return;
            M3EHaptics.selectionClick();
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

    // A tab bar of tabs, one selected, as the KMP kit's selectable group of
    // Role.Tab segments; inside the scroll view, whose node is no tab.
    final tabBar = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: row,
    );

    return SizedBox(
      height: math.max(height, touchTarget.height),
      child: scrollable
          ? SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: tabBar,
            )
          : tabBar,
    );
  }

  /// Pill corners at the outer ends of the row (its start for the first
  /// segment, its end for the last, as in the KMP kit), 6dp inside.
  BorderRadiusDirectional _normalRadiusByPosition({
    required bool isFirst,
    required bool isLast,
    required double pill,
  }) {
    final start = Radius.circular(isFirst ? pill : 6);
    final end = Radius.circular(isLast ? pill : 6);
    return BorderRadiusDirectional.only(
      topStart: start,
      bottomStart: start,
      topEnd: end,
      bottomEnd: end,
    );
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
    required this.height,
    required this.touchTarget,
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

  /// The drawn height.
  final double height;

  /// The touch target reserved around the drawn segment.
  final Size touchTarget;
  final bool disableAnimations;
  final VoidCallback onTap;

  /// Compose's `StateTokens.PressedStateLayerOpacity`, the alpha of the
  /// theme ripple on press (Ripple.kt).
  static const double _pressedRippleAlpha = 0.10;

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = selected ? selectedRadius : normalRadius;
    final duration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: M3ETokens.motionSegmentMorphMs);
    const curve = M3EEasing.easeOutCubic;
    final targetFg = selected
        ? selectedForegroundColor
        : unselectedForegroundColor;

    // The KMP kit animates the corners, the container and the content color
    // together (animateDpAsState, animateColorAsState), the colors in Oklab.
    return TweenAnimationBuilder<BorderRadius?>(
      tween: BorderRadiusTween(end: effectiveRadius),
      duration: duration,
      curve: curve,
      builder: (context, radius, _) => TweenAnimationBuilder<Color?>(
        tween: M3EColorTween(end: selected ? selectedColor : unselectedColor),
        duration: duration,
        curve: curve,
        builder: (context, background, _) => TweenAnimationBuilder<Color?>(
          tween: M3EColorTween(end: targetFg),
          duration: duration,
          curve: curve,
          builder: (context, foreground, _) {
            final fg = foreground ?? targetFg;
            // Compose's theme ripple in the segment's content colour, which
            // the KMP segment sets to its label's, as SegmentedButton's
            // Surface does (SegmentedButton.kt:244-245; Ripple.kt
            // DelegatingThemeAwareRippleNode.calculateColor), at the pressed
            // state's 10% (StateTokens.PressedStateLayerOpacity). Flutter's
            // own grey splash and press highlight are not Compose's.
            final rippleColor = fg.withValues(alpha: _pressedRippleAlpha);
            final labelWidget = Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.m3eTypography.segmentLabel.copyWith(color: fg),
            );
            return Semantics(
              role: SemanticsRole.tab,
              container: true,
              selected: selected,
              child: M3ETouchTarget(
                minSize: touchTarget,
                child: SizedBox(
                  height: height,
                  child: Material(
                    color: background,
                    borderRadius: radius ?? effectiveRadius,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      splashColor: rippleColor,
                      highlightColor: Colors.transparent,
                      child: Container(
                        height: double.infinity,
                        padding: padding,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (icon != null) ...[
                              Icon(icon, size: 14, color: fg),
                              const SizedBox(width: 5),
                            ],
                            if (boundedWidth)
                              Flexible(child: labelWidget)
                            else
                              labelWidget,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
