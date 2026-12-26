import 'dart:math' as math;

import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_state_layer.dart';
import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_colors.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import '../theme/m3e_typography.dart';

/// One segment of an [M3EPillSegmentedControl].
class M3EPillSegmentItem<T> {
  /// Creates a segment for [value].
  const M3EPillSegmentItem({
    required this.value,
    required this.label,
    this.icon,
  });

  /// The value this segment stands for: the control reports it when the
  /// segment is tapped, and selects the segment when its own value equals
  /// it.
  final T value;

  /// The segment's text, on one line.
  final String label;

  /// A 14-logical-pixel icon before [label]; none when null.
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
  /// Creates a segmented control of [items], with the one whose value is
  /// [value] selected.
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

  /// The selected segment's value; no segment is selected when none of
  /// [items] has it.
  final T value;

  /// The segments, from the start side. With none, the control shows
  /// nothing.
  final List<M3EPillSegmentItem<T>> items;

  /// Called with a segment's value when the user taps an unselected
  /// segment.
  ///
  /// The control does not change its own selection: rebuild it with the new
  /// [value].
  final ValueChanged<T> onChanged;

  /// The segments' drawn height, in logical pixels. Defaults to 40.
  final double height;

  /// The space between two segments, in logical pixels. Defaults to 3.
  final double dividerWidth;

  /// The selected segment's corners; a full pill, half of [height], when
  /// null.
  ///
  /// The other segments are round as a pill at the row's two ends, and 6
  /// logical pixels round where they face another segment. The corners
  /// morph from one to the other as the selection changes.
  final BorderRadius? selectedRadius;

  /// The selected segment's fill; the scheme's primary when null.
  final Color? selectedColor;

  /// The other segments' fill; the scheme's
  /// [M3EColorSchemeX.insetSurfaceColor] when null.
  final Color? unselectedColor;

  /// The selected segment's label and icon color; the scheme's onPrimary
  /// when null.
  final Color? selectedForegroundColor;

  /// The other segments' label and icon color; the scheme's
  /// onSurfaceVariant when null.
  final Color? unselectedForegroundColor;

  /// The color of the space between segments; transparent when null.
  final Color? dividerColor;

  /// Whether the segments share the control's whole width equally, a label
  /// that does not fit ending in an ellipsis. Defaults to true.
  ///
  /// When false, or when [scrollable], each segment is as wide as its
  /// content, and at least [itemMinWidth].
  final bool equalWidth;

  /// Whether the row scrolls horizontally, for segments that may not fit.
  /// Defaults to false.
  final bool scrollable;

  /// The narrowest a segment gets when the segments are not of equal width,
  /// in logical pixels; no minimum when null.
  final double? itemMinWidth;

  /// The space inside each segment around its content. Defaults to 12
  /// logical pixels at each side.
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
    final motion = M3EMotionScheme.of(context);
    final morphSpring = disableAnimations ? null : motion.fastSpatial;
    final colorSpring = disableAnimations ? null : motion.defaultEffects;
    final targetFg = selected
        ? selectedForegroundColor
        : unselectedForegroundColor;

    // The KMP kit animates the corners with the theme's fast spatial spring
    // and the container and content colors with its default effects spring
    // (animateDpAsState, animateColorAsState), the colors in Oklab.
    return M3ESpringTweenBuilder<BorderRadius?>(
      tween: BorderRadiusTween(end: effectiveRadius),
      spring: morphSpring,
      builder: (context, radius, _) => M3ESpringTweenBuilder<Color?>(
        tween: M3EColorTween(end: selected ? selectedColor : unselectedColor),
        spring: colorSpring,
        builder: (context, background, _) => M3ESpringTweenBuilder<Color?>(
          tween: M3EColorTween(end: targetFg),
          spring: colorSpring,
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
                    // A corner the spring takes past 0 is drawn square
                    // (BorderRadius.toRRect clamps it), as Compose's
                    // RoundedCornerShape draws a negative one.
                    borderRadius: radius ?? effectiveRadius,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      splashColor: rippleColor,
                      highlightColor: Colors.transparent,
                      hoverColor: fg.withValues(
                        alpha: m3eHoverStateLayerOpacity,
                      ),
                      focusColor: fg.withValues(
                        alpha: m3eFocusStateLayerOpacity,
                      ),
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
