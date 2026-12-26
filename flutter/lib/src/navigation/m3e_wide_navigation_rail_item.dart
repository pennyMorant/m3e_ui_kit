/*
 * Copyright 2024 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: a Dart port of WideNavigationRailItem and
 * WideNavigationRailItemDefaults from WideNavigationRail.kt, and of the parts
 * of NavigationItem.kt they use (AnimatedNavigationItem with its
 * AnimatedMeasurePolicy, TopIconOrIconOnlyMeasurePolicy for items without a
 * label, StyledLabel and DynamicPaddingValues), from androidx.compose.material3
 * 1.5.0, with the values of the tokens files NavigationRailBaselineItemTokens.kt,
 * NavigationRailVerticalItemTokens.kt, NavigationRailHorizontalItemTokens.kt
 * and NavigationRailColorTokens.kt inlined, and the springs of the theme's
 * M3EMotionScheme (Compose's MotionScheme). The item jumps to its end state when the platform asks for reduced
 * motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show clampDouble;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import 'm3e_short_navigation_bar.dart'
    show M3ENavigationItemColors, M3ENavigationItemIconPosition;
import 'm3e_wide_navigation_rail.dart';

// NavigationRailBaselineItemTokens.IconSize.
const double _iconSize = 24;

// NavigationRailVerticalItemTokens (icon on top).
const double _topIconIndicatorWidth = 56;
const double _topIconIndicatorHeight = 32;
const double _topIconIndicatorToLabelPadding = 4; // IconLabelSpace

// NavigationRailHorizontalItemTokens (icon at the start).
const double _startIconIndicatorHeight = 56;
const double _startIconToLabelPadding = 8; // IconLabelSpace
const double _startIconIndicatorLeadingSpace = 16; // FullWidthLeadingSpace

// WideNavigationRail.kt's WNRItemHorizontalPadding and
// WNRItemNoLabelIndicatorPadding.
const double _itemHorizontalPadding = 20;
const double _noLabelIndicatorPadding =
    (_topIconIndicatorWidth - _iconSize) / 2;

// Compose's LocalMinimumInteractiveComponentSize default, as the short bar.
const double _minimumInteractiveSize = 48;

// Compose's DisabledAlpha.
const double _disabledAlpha = 0.38;

// RippleDefaults.RippleAlpha (StateTokens).
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

/// Compose's `Spring.DefaultDisplacementThreshold`, where its Float springs
/// end.
const double _floatVisibilityThreshold = 0.01;

/// Springs [controller] to [target] from its value with its velocity, as a
/// retargeted Compose `Animatable` does, and ends within Compose's
/// visibility threshold, snapping to the target.
void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring,
) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      controller.value,
      target,
      controller.velocity,
      tolerance: Tolerance(
        distance: _floatVisibilityThreshold,
        velocity: _floatVisibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// Compose's `lerp`, which does not clamp [fraction].
double _lerp(double start, double stop, double fraction) =>
    start + (stop - start) * fraction;

/// Default values of [M3EWideNavigationRailItem], from Compose's
/// `WideNavigationRailItemDefaults`.
abstract final class M3EWideNavigationRailItemDefaults {
  /// The indicator's padding around a 24dp icon when the icon is on top of
  /// the label, as in a collapsed rail: 16dp at the sides and 4dp above and
  /// below, for a 56x32dp indicator. Compose's `IndicatorCollapsedPadding`.
  static const EdgeInsets indicatorCollapsedPadding = EdgeInsets.symmetric(
    horizontal: (_topIconIndicatorWidth - _iconSize) / 2,
    vertical: (_topIconIndicatorHeight - _iconSize) / 2,
  );

  /// The indicator's padding when the icon is at the start of the label, as
  /// in an expanded rail: 16dp at the sides and 16dp above and below a 24dp
  /// icon, for a 56dp tall indicator. Compose's `IndicatorExpandedPadding`.
  static const EdgeInsets indicatorExpandedPadding = EdgeInsets.symmetric(
    horizontal: _startIconIndicatorLeadingSpace,
    vertical: (_startIconIndicatorHeight - _iconSize) / 2,
  );

  /// Where an item's icon goes in a rail that is [railExpanded] or not: at
  /// the start of the label when expanded, on top of it when collapsed.
  /// Compose's `iconPositionFor`.
  static M3ENavigationItemIconPosition iconPositionFor(bool railExpanded) {
    return railExpanded
        ? M3ENavigationItemIconPosition.start
        : M3ENavigationItemIconPosition.top;
  }

  /// The item colors from `NavigationRailColorTokens`, as Compose's
  /// `WideNavigationRailItemDefaults.colors()`.
  static M3ENavigationItemColors colors(ColorScheme scheme) {
    return M3ENavigationItemColors(
      selectedIconColor: scheme.onSecondaryContainer,
      selectedTextColorTopIconPosition: scheme.secondary,
      // Compose uses ItemActiveIcon here until a token exists.
      selectedTextColorStartIconPosition: scheme.onSecondaryContainer,
      selectedIndicatorColor: scheme.secondaryContainer,
      unselectedIconColor: scheme.onSurfaceVariant,
      unselectedTextColor: scheme.onSurfaceVariant,
      disabledIconColor: scheme.onSurfaceVariant.withValues(
        alpha: _disabledAlpha,
      ),
      disabledTextColor: scheme.onSurfaceVariant.withValues(
        alpha: _disabledAlpha,
      ),
    );
  }
}

/// Material 3 Expressive wide navigation rail item: a port of Compose's
/// `WideNavigationRailItem`, for [M3EWideNavigationRail] and
/// [M3EModalWideNavigationRail].
///
/// The whole item is tappable. Its label, if any, is always shown: below the
/// icon when the icon position is [M3ENavigationItemIconPosition.top] (a
/// collapsed rail), beside it when it is
/// [M3ENavigationItemIconPosition.start] (an expanded rail). When the
/// position changes, the item animates between the two on the theme's
/// default spatial spring: the indicator reshapes from a 56x32dp pill around
/// the icon to a 56dp tall pill around the icon and the label, the label
/// fades out, switches from labelMedium to labelLarge and fades back in
/// beside the icon.
///
/// When [selected], the indicator grows from its start edge on the same
/// spring and fades in with it; the ripple and the hover and focus state
/// layers are drawn inside the indicator's bounds. An item without a label
/// has a 56dp circular indicator.
class M3EWideNavigationRailItem extends StatefulWidget {
  /// Creates a wide navigation rail item.
  const M3EWideNavigationRailItem({
    super.key,
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.label,
    this.railExpanded,
    this.enabled = true,
    this.iconPosition,
    this.colors,
    this.indicatorCollapsedPadding =
        M3EWideNavigationRailItemDefaults.indicatorCollapsedPadding,
    this.indicatorExpandedPadding =
        M3EWideNavigationRailItemDefaults.indicatorExpandedPadding,
    this.tooltip,
  });

  /// Whether this item is selected.
  final bool selected;

  /// Called when the item is tapped.
  final VoidCallback onTap;

  /// The item's icon, typically an [Icon]. It gets the item's icon color and
  /// a 24dp size from the ambient [IconTheme].
  final Widget icon;

  /// The item's label, typically a [Text]. It names the item for
  /// accessibility, so it's recommended to always have one.
  final Widget? label;

  /// Whether the rail this item is in is expanded, which sets the default
  /// [iconPosition]. Compose requires it; here it defaults to the enclosing
  /// rail's (see [M3EWideNavigationRail.expandedOf]), or false outside one.
  final bool? railExpanded;

  /// When false, the item ignores taps, uses the disabled colors and is
  /// reported as disabled to accessibility services.
  final bool enabled;

  /// Where the icon sits relative to the label. Defaults to
  /// [M3EWideNavigationRailItemDefaults.iconPositionFor] of [railExpanded].
  final M3ENavigationItemIconPosition? iconPosition;

  /// The item's colors. Defaults to
  /// [M3EWideNavigationRailItemDefaults.colors] of the theme's color scheme.
  final M3ENavigationItemColors? colors;

  /// The indicator's padding around the icon when the icon is on top of the
  /// label. As the icon moves to the start, the padding moves to
  /// [indicatorExpandedPadding] with it, as Compose's
  /// `WideNavigationRailItemDefaults.indicatorPadding` does; pass the same
  /// padding to both for one that does not change.
  final EdgeInsetsGeometry indicatorCollapsedPadding;

  /// The indicator's padding around the icon and the label when the icon is
  /// at the start of the label.
  final EdgeInsetsGeometry indicatorExpandedPadding;

  /// An optional tooltip message. Compose's item has none; this is for apps
  /// that set one on their destinations, as the short navigation bar's items
  /// take one.
  final String? tooltip;

  @override
  State<M3EWideNavigationRailItem> createState() =>
      _M3EWideNavigationRailItemState();
}

class _M3EWideNavigationRailItemState extends State<M3EWideNavigationRailItem>
    with TickerProviderStateMixin {
  // The indicator's progress: 0 hidden, 1 fully shown. The expressive spring
  // overshoots 1 a little, which widens the indicator past its size.
  late final AnimationController _indicatorProgress;

  // Compose's iconPositionProgress: 0 with the icon on top, 1 at the start.
  // Created with the first icon position, which needs the enclosing rail.
  AnimationController? _iconPositionProgress;
  M3ENavigationItemIconPosition? _iconPosition;

  // Compose's textStyle: labelMedium while the progress is under 0.5, where
  // the label is invisible, labelLarge from there.
  bool _topLabelStyle = true;

  // Compose's StyledLabel animates its color on the default effects spring.
  late final AnimationController _labelColorProgress;
  Color? _labelColorFrom;
  Color? _labelColorTo;

  Color get _labelColor => M3EColorTween.lerpOklab(
    _labelColorFrom!,
    _labelColorTo!,
    clampDouble(_labelColorProgress.value, 0, 1),
  );

  @override
  void initState() {
    super.initState();
    _indicatorProgress = AnimationController.unbounded(
      vsync: this,
      value: widget.selected ? 1.0 : 0.0,
    );
    _labelColorProgress = AnimationController.unbounded(vsync: this, value: 1);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTargets();
  }

  @override
  void didUpdateWidget(M3EWideNavigationRailItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      final target = widget.selected ? 1.0 : 0.0;
      if (m3eReducedMotionOf(context)) {
        _indicatorProgress.value = target;
      } else {
        // Compose: animateFloatAsState with MotionSchemeKeyTokens
        // .DefaultSpatial.
        _animateSpring(
          _indicatorProgress,
          target,
          M3EMotionScheme.of(context).defaultSpatial,
        );
      }
    }
    _syncTargets();
  }

  M3ENavigationItemColors _colors() {
    return widget.colors ??
        M3EWideNavigationRailItemDefaults.colors(Theme.of(context).colorScheme);
  }

  /// Starts the icon position and label color animations towards the
  /// current widget's, rail's and theme's values.
  void _syncTargets() {
    final reducedMotion = m3eReducedMotionOf(context);
    final railExpanded =
        widget.railExpanded ?? M3EWideNavigationRail.expandedOf(context);
    final position =
        widget.iconPosition ??
        M3EWideNavigationRailItemDefaults.iconPositionFor(
          railExpanded ?? false,
        );
    final positionTarget = position == M3ENavigationItemIconPosition.top
        ? 0.0
        : 1.0;
    final progress = _iconPositionProgress;
    if (progress == null) {
      _iconPositionProgress = AnimationController.unbounded(
        vsync: this,
        value: positionTarget,
      )..addListener(_onIconPositionTick);
      _topLabelStyle = positionTarget < 0.5;
    } else if (position != _iconPosition) {
      if (reducedMotion) {
        progress.value = positionTarget;
      } else {
        // Compose: animateFloatAsState with MotionSchemeKeyTokens
        // .DefaultSpatial.
        _animateSpring(
          progress,
          positionTarget,
          M3EMotionScheme.of(context).defaultSpatial,
        );
      }
    }
    _iconPosition = position;

    final labelColor = _colors().textColor(
      selected: widget.selected,
      enabled: widget.enabled,
      isIconPositionTop: position == M3ENavigationItemIconPosition.top,
    );
    if (_labelColorTo == null) {
      _labelColorFrom = labelColor;
      _labelColorTo = labelColor;
    } else if (labelColor != _labelColorTo) {
      _labelColorFrom = _labelColor;
      _labelColorTo = labelColor;
      if (reducedMotion) {
        _labelColorProgress.value = 1;
      } else {
        // Compose: animateColorAsState with MotionSchemeKeyTokens
        // .DefaultEffects, which lerps in Oklab.
        _labelColorProgress.value = 0;
        _animateSpring(
          _labelColorProgress,
          1,
          M3EMotionScheme.of(context).defaultEffects,
        );
      }
    }
  }

  void _onIconPositionTick() {
    final top = _iconPositionProgress!.value < 0.5;
    if (top != _topLabelStyle) setState(() => _topLabelStyle = top);
  }

  @override
  void dispose() {
    _indicatorProgress.dispose();
    _iconPositionProgress?.dispose();
    _labelColorProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _colors();
    final textDirection = Directionality.of(context);
    final isIconPositionTop =
        _iconPosition == M3ENavigationItemIconPosition.top;
    // Compose's ripple takes LocalContentColor, which the rail sets.
    final rippleColor =
        IconTheme.of(context).color ?? theme.colorScheme.onSurface;
    final labelStyle =
        (_topLabelStyle
            ? theme.textTheme.labelMedium
            : theme.textTheme.labelLarge) ??
        const TextStyle();

    final label = widget.label;
    Widget item = _WideRailItemLayout(
      indicatorProgress: _indicatorProgress,
      iconPositionProgress: _iconPositionProgress!,
      indicatorColor: colors.selectedIndicatorColor,
      isIconPositionTop: isIconPositionTop,
      collapsedPadding: widget.indicatorCollapsedPadding.resolve(textDirection),
      expandedPadding: widget.indicatorExpandedPadding.resolve(textDirection),
      textDirection: textDirection,
      icon: IconTheme.merge(
        data: IconThemeData(
          color: colors.iconColor(
            selected: widget.selected,
            enabled: widget.enabled,
          ),
          size: _iconSize,
        ),
        child: widget.icon,
      ),
      label: label == null
          ? null
          : AnimatedBuilder(
              animation: _labelColorProgress,
              builder: (context, child) => DefaultTextStyle.merge(
                style: labelStyle.copyWith(color: _labelColor),
                child: child!,
              ),
              child: label,
            ),
      // Drawn over the icon and label, like Compose's indicator ripple. It
      // covers the whole item, so the whole item is tappable, but draws its
      // ink only inside the indicator's bounds.
      inkLayer: Material(
        type: MaterialType.transparency,
        child: _IndicatorInkResponse(
          onTap: widget.enabled ? widget.onTap : null,
          // Compose's plain ripple(), not the theme's InkSparkle.
          splashFactory: InkRipple.splashFactory,
          customBorder: const StadiumBorder(),
          splashColor: rippleColor.withValues(alpha: _pressedStateLayerOpacity),
          highlightColor: Colors.transparent,
          hoverColor: rippleColor.withValues(alpha: _hoverStateLayerOpacity),
          focusColor: rippleColor.withValues(alpha: _focusStateLayerOpacity),
          child: const SizedBox.expand(),
        ),
      ),
    );

    final tooltip = widget.tooltip;
    if (tooltip != null) {
      item = Tooltip(message: tooltip, child: item);
    }

    // Compose: Modifier.selectable(role = Role.Tab), which merges the label
    // into the item's semantics, as the short navigation bar's items.
    return Semantics(
      container: true,
      selected: widget.selected,
      enabled: widget.enabled,
      role: SemanticsRole.tab,
      child: item,
    );
  }
}

/// An [InkResponse] that draws its ink only in the bounds of the
/// [_RenderWideRailItem] indicator above it.
class _IndicatorInkResponse extends InkResponse {
  const _IndicatorInkResponse({
    super.onTap,
    super.splashFactory,
    super.customBorder,
    super.splashColor,
    super.highlightColor,
    super.hoverColor,
    super.focusColor,
    super.child,
  }) : super(containedInkWell: true, highlightShape: BoxShape.rectangle);

  @override
  RectCallback? getRectCallback(RenderBox referenceBox) {
    return () {
      RenderObject? node = referenceBox.parent;
      while (node != null && node is! _RenderWideRailItem) {
        node = node.parent;
      }
      if (node is! _RenderWideRailItem) {
        return Offset.zero & referenceBox.size;
      }
      final rect = node.rippleRect;
      final topLeft = referenceBox.globalToLocal(
        node.localToGlobal(rect.topLeft),
      );
      return topLeft & rect.size;
    };
  }
}

// ---------------------------------------------------------------------------
// Item layout: Compose's AnimatedNavigationItemLayout with its
// AnimatedMeasurePolicy, and TopIconOrIconOnlyMeasurePolicy without a label.
// ---------------------------------------------------------------------------

enum _ItemSlot { icon, label, inkLayer }

class _WideRailItemLayout
    extends SlottedMultiChildRenderObjectWidget<_ItemSlot, RenderBox> {
  const _WideRailItemLayout({
    required this.indicatorProgress,
    required this.iconPositionProgress,
    required this.indicatorColor,
    required this.isIconPositionTop,
    required this.collapsedPadding,
    required this.expandedPadding,
    required this.textDirection,
    required this.icon,
    required this.label,
    required this.inkLayer,
  });

  final Animation<double> indicatorProgress;
  final Animation<double> iconPositionProgress;
  final Color indicatorColor;
  final bool isIconPositionTop;
  final EdgeInsets collapsedPadding;
  final EdgeInsets expandedPadding;
  final TextDirection textDirection;
  final Widget icon;
  final Widget? label;
  final Widget inkLayer;

  @override
  Iterable<_ItemSlot> get slots => _ItemSlot.values;

  @override
  Widget? childForSlot(_ItemSlot slot) {
    return switch (slot) {
      _ItemSlot.icon => icon,
      _ItemSlot.label => label,
      _ItemSlot.inkLayer => inkLayer,
    };
  }

  @override
  _RenderWideRailItem createRenderObject(BuildContext context) {
    return _RenderWideRailItem(
      indicatorProgress: indicatorProgress,
      iconPositionProgress: iconPositionProgress,
      indicatorColor: indicatorColor,
      isIconPositionTop: isIconPositionTop,
      collapsedPadding: collapsedPadding,
      expandedPadding: expandedPadding,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWideRailItem renderObject,
  ) {
    renderObject
      ..indicatorProgress = indicatorProgress
      ..iconPositionProgress = iconPositionProgress
      ..indicatorColor = indicatorColor
      ..isIconPositionTop = isIconPositionTop
      ..collapsedPadding = collapsedPadding
      ..expandedPadding = expandedPadding
      ..textDirection = textDirection;
  }
}

/// Where the parts of an item go, for a given size of the item.
class _ItemGeometry {
  const _ItemGeometry({
    required this.size,
    required this.contentOffset,
    required this.contentWidth,
    required this.iconOffset,
    required this.labelOffset,
    required this.labelAlpha,
    required this.rippleRect,
    required this.indicatorWidth,
    required this.indicatorMaxWidth,
    required this.indicatorTop,
    required this.indicatorHeight,
    required this.indicatorCentered,
  });

  final Size size;

  /// Where Compose's measured content goes in the item: centered, when the
  /// item's constraints make it bigger or smaller than its content.
  final Offset contentOffset;
  final double contentWidth;
  final Offset iconOffset;
  final Offset labelOffset;
  final double labelAlpha;

  /// The indicator's bounds at full size, where the ink is drawn.
  final Rect rippleRect;

  /// The indicator's full width; the animated width is this times the
  /// selection progress, at most [indicatorMaxWidth].
  final double indicatorWidth;
  final double indicatorMaxWidth;
  final double indicatorTop;
  final double indicatorHeight;

  /// Whether the indicator grows from its center (an item without a label)
  /// rather than from its start edge.
  final bool indicatorCentered;
}

class _RenderWideRailItem extends RenderBox
    with SlottedContainerRenderObjectMixin<_ItemSlot, RenderBox> {
  _RenderWideRailItem({
    required this._indicatorProgress,
    required this._iconPositionProgress,
    required this._indicatorColor,
    required this._isIconPositionTop,
    required this._collapsedPadding,
    required this._expandedPadding,
    required this._textDirection,
  });

  Animation<double> get indicatorProgress => _indicatorProgress;
  Animation<double> _indicatorProgress;
  set indicatorProgress(Animation<double> value) {
    if (_indicatorProgress == value) return;
    if (attached) _indicatorProgress.removeListener(markNeedsPaint);
    _indicatorProgress = value;
    if (attached) _indicatorProgress.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  Animation<double> get iconPositionProgress => _iconPositionProgress;
  Animation<double> _iconPositionProgress;
  set iconPositionProgress(Animation<double> value) {
    if (_iconPositionProgress == value) return;
    if (attached) _iconPositionProgress.removeListener(markNeedsLayout);
    _iconPositionProgress = value;
    if (attached) _iconPositionProgress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  Color get indicatorColor => _indicatorColor;
  Color _indicatorColor;
  set indicatorColor(Color value) {
    if (_indicatorColor == value) return;
    _indicatorColor = value;
    markNeedsPaint();
  }

  bool get isIconPositionTop => _isIconPositionTop;
  bool _isIconPositionTop;
  set isIconPositionTop(bool value) {
    if (_isIconPositionTop == value) return;
    _isIconPositionTop = value;
    markNeedsLayout();
  }

  EdgeInsets get collapsedPadding => _collapsedPadding;
  EdgeInsets _collapsedPadding;
  set collapsedPadding(EdgeInsets value) {
    if (_collapsedPadding == value) return;
    _collapsedPadding = value;
    markNeedsLayout();
  }

  EdgeInsets get expandedPadding => _expandedPadding;
  EdgeInsets _expandedPadding;
  set expandedPadding(EdgeInsets value) {
    if (_expandedPadding == value) return;
    _expandedPadding = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _icon => childForSlot(_ItemSlot.icon);
  RenderBox? get _label => childForSlot(_ItemSlot.label);
  RenderBox? get _inkLayer => childForSlot(_ItemSlot.inkLayer);

  bool get _isRtl => textDirection == TextDirection.rtl;

  _ItemGeometry? _geometry;
  final LayerHandle<OpacityLayer> _labelOpacityLayer =
      LayerHandle<OpacityLayer>();

  /// The indicator's full-size bounds, where the ripple and the state layers
  /// are drawn.
  Rect get rippleRect => _geometry?.rippleRect ?? Offset.zero & size;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _indicatorProgress.addListener(markNeedsPaint);
    _iconPositionProgress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _indicatorProgress.removeListener(markNeedsPaint);
    _iconPositionProgress.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _labelOpacityLayer.layer = null;
    super.dispose();
  }

  /// The icon position progress Compose's measure policy reads: at least 0.
  double get _progress => math.max(0.0, _iconPositionProgress.value);

  /// Compose's DynamicPaddingValues: the padding lerped by the clamped
  /// icon position progress.
  EdgeInsets get _padding => EdgeInsets.lerp(
    collapsedPadding,
    expandedPadding,
    clampDouble(_progress, 0, 1),
  )!;

  // Compose: Modifier.defaultMinSize(LocalMinimumInteractiveComponentSize)
  // applies only to a dimension that's otherwise unconstrained.
  BoxConstraints _withDefaultMinSize(BoxConstraints constraints) {
    return constraints.copyWith(
      minWidth: constraints.minWidth == 0
          ? math.min(_minimumInteractiveSize, constraints.maxWidth)
          : null,
      minHeight: constraints.minHeight == 0
          ? math.min(_minimumInteractiveSize, constraints.maxHeight)
          : null,
    );
  }

  // Compose: AnimatedMeasurePolicy.maxIntrinsicWidth, or the measured width
  // of TopIconOrIconOnlyMeasurePolicy without a label, then defaultMinSize.
  double _intrinsicWidth(double iconWidth, double labelWidth) {
    final double width;
    if (_label == null) {
      width =
          iconWidth + _noLabelIndicatorPadding * 2 + _itemHorizontalPadding * 2;
    } else {
      final padding = _padding;
      final indicatorHorizontalPadding = padding.horizontal;
      if (isIconPositionTop) {
        width = math.max(
          labelWidth,
          iconWidth + indicatorHorizontalPadding + _itemHorizontalPadding * 2,
        );
      } else {
        width =
            iconWidth +
            labelWidth +
            indicatorHorizontalPadding +
            _startIconToLabelPadding +
            _itemHorizontalPadding;
      }
    }
    return math.max(width, _minimumInteractiveSize);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _intrinsicWidth(
      _icon?.getMaxIntrinsicWidth(height) ?? 0,
      _label?.getMaxIntrinsicWidth(height) ?? 0,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return _intrinsicWidth(
      _icon?.getMinIntrinsicWidth(height) ?? 0,
      _label?.getMinIntrinsicWidth(height) ?? 0,
    );
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    return _computeGeometry(
      BoxConstraints(maxWidth: width),
      ChildLayoutHelper.dryLayoutChild,
    ).size.height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    return _computeGeometry(constraints, ChildLayoutHelper.dryLayoutChild).size;
  }

  @override
  void performLayout() {
    final geometry = _computeGeometry(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    _geometry = geometry;
    size = geometry.size;

    final icon = _icon;
    if (icon != null) _setOffset(icon, geometry.iconOffset);
    final label = _label;
    if (label != null) _setOffset(label, geometry.labelOffset);
    final inkLayer = _inkLayer;
    if (inkLayer != null) {
      inkLayer.layout(BoxConstraints.tight(size));
      _setOffset(inkLayer, Offset.zero);
    }
  }

  void _setOffset(RenderBox child, Offset offset) {
    (child.parentData! as BoxParentData).offset = offset;
  }

  _ItemGeometry _computeGeometry(
    BoxConstraints incoming,
    ChildLayouter layoutChild,
  ) {
    final constraints = _withDefaultMinSize(incoming);
    final loose = constraints.loosen();
    final icon = _icon;
    final label = _label;

    if (label == null) {
      // TopIconOrIconOnlyMeasurePolicy(hasLabel = false): a circular
      // indicator around the icon, everything centered (placeIcon).
      final iconSize = icon == null
          ? Size.zero
          : layoutChild(
              icon,
              loose.deflate(const EdgeInsets.all(_noLabelIndicatorPadding)),
            );
      final indicatorWidth = iconSize.width + _noLabelIndicatorPadding * 2;
      final ripple = loose.constrain(
        Size(indicatorWidth, iconSize.height + _noLabelIndicatorPadding * 2),
      );
      final width = constraints.constrainWidth(
        ripple.width + _itemHorizontalPadding * 2,
      );
      final height = constraints.constrainHeight(ripple.height);
      return _ItemGeometry(
        size: Size(width, height),
        contentOffset: Offset.zero,
        contentWidth: width,
        iconOffset: Offset(
          (width - iconSize.width) / 2,
          (height - iconSize.height) / 2,
        ),
        labelOffset: Offset.zero,
        labelAlpha: 1,
        rippleRect: Rect.fromLTWH(
          (width - ripple.width) / 2,
          (height - ripple.height) / 2,
          ripple.width,
          ripple.height,
        ),
        indicatorWidth: indicatorWidth,
        indicatorMaxWidth: loose.maxWidth,
        indicatorTop: (height - ripple.height) / 2,
        indicatorHeight: ripple.height,
        indicatorCentered: true,
      );
    }

    // AnimatedMeasurePolicy.
    final progress = _progress;
    final iconSize = icon == null ? Size.zero : layoutChild(icon, loose);
    final labelSize = layoutChild(label, loose);
    final padding = _padding;
    final paddingStart = _isRtl ? padding.right : padding.left;
    final indicatorHorizontalPadding = padding.horizontal;
    final indicatorVerticalPadding = padding.vertical;

    final indicatorWidth =
        _lerp(
          iconSize.width,
          iconSize.width + labelSize.width + _startIconToLabelPadding,
          progress,
        ) +
        indicatorHorizontalPadding;
    final indicatorHeight =
        _lerp(
          iconSize.height,
          math.max(iconSize.height, labelSize.height),
          progress,
        ) +
        indicatorVerticalPadding;
    final ripple = loose.constrain(Size(indicatorWidth, indicatorHeight));

    // placeAnimatedLabelAndIcon, in the item's start-relative coordinates.
    final widthTopIcon = loose.constrainWidth(
      math.max(
        labelSize.width,
        iconSize.width +
            _itemHorizontalPadding * 2 +
            indicatorHorizontalPadding,
      ),
    );
    final widthStartIcon = loose.constrainWidth(
      ripple.width + _itemHorizontalPadding,
    );
    final width = widthTopIcon + (widthStartIcon - widthTopIcon) * progress;
    final heightTopIcon = loose.constrainHeight(
      ripple.height + _topIconIndicatorToLabelPadding + labelSize.height,
    );
    final heightStartIcon = loose.constrainHeight(ripple.height);
    final height = _lerp(heightTopIcon, heightStartIcon, progress);

    final rippleX = _lerp(
      _itemHorizontalPadding,
      (_itemHorizontalPadding + width - ripple.width) / 2,
      progress,
    );
    final iconX = _itemHorizontalPadding + paddingStart;
    final iconYTopIcon = padding.top;
    final iconYStartIcon = (height - iconSize.height) / 2 - iconYTopIcon;
    final iconY = _lerp(0, iconYStartIcon, progress) + iconYTopIcon;

    final labelXTopIcon =
        ((iconSize.width +
                indicatorHorizontalPadding +
                _itemHorizontalPadding * 2) -
            labelSize.width) /
        2;
    final labelYTopIcon =
        iconY +
        iconSize.height +
        padding.bottom +
        _topIconIndicatorToLabelPadding;
    final labelXStartIconHorizontalOffset = isIconPositionTop && progress > 0
        ? 0.0
        : _itemHorizontalPadding * (1 - progress);
    final labelXStartIcon =
        iconX +
        iconSize.width +
        _startIconToLabelPadding -
        labelXStartIconHorizontalOffset;
    final labelYStartIcon = (height - labelSize.height) / 2;
    final labelX = progress < 0.5 ? labelXTopIcon : labelXStartIcon * progress;
    final labelY = progress < 0.5 ? labelYTopIcon : labelYStartIcon;

    // Compose's layout() may report a size outside the constraints; its
    // parent then centers the content in the constrained size.
    final size = constraints.constrain(Size(width, height));
    final contentOffset = Offset(
      (size.width - width) / 2,
      (size.height - height) / 2,
    );
    // placeRelative: mirrored in the content's width for right-to-left.
    double relative(double x, double childWidth) =>
        _isRtl ? width - x - childWidth : x;

    return _ItemGeometry(
      size: size,
      contentOffset: contentOffset,
      contentWidth: width,
      iconOffset:
          contentOffset + Offset(relative(iconX, iconSize.width), iconY),
      labelOffset:
          contentOffset + Offset(relative(labelX, labelSize.width), labelY),
      labelAlpha: clampDouble(4 * (progress - 0.5) * (progress - 0.5), 0, 1),
      rippleRect: Rect.fromLTWH(
        contentOffset.dx + relative(rippleX, ripple.width),
        contentOffset.dy,
        ripple.width,
        ripple.height,
      ),
      indicatorWidth: indicatorWidth,
      indicatorMaxWidth: loose.maxWidth,
      indicatorTop: contentOffset.dy,
      indicatorHeight: ripple.height,
      indicatorCentered: false,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _paintIndicator(context.canvas, offset);
    // Compose's order: indicator, icon, label, then the ripple on top.
    final icon = _icon;
    if (icon != null) _paintChild(context, icon, offset);
    final label = _label;
    final alpha = _geometry?.labelAlpha ?? 1;
    if (label != null && alpha > 0) {
      if (alpha >= 1) {
        _labelOpacityLayer.layer = null;
        _paintChild(context, label, offset);
      } else {
        _labelOpacityLayer.layer = context.pushOpacity(
          offset,
          (alpha * 255).round(),
          (context, offset) => _paintChild(context, label, offset),
          oldLayer: _labelOpacityLayer.layer,
        );
      }
    } else {
      _labelOpacityLayer.layer = null;
    }
    final inkLayer = _inkLayer;
    if (inkLayer != null) _paintChild(context, inkLayer, offset);
  }

  void _paintChild(PaintingContext context, RenderBox child, Offset offset) {
    context.paintChild(
      child,
      offset + (child.parentData! as BoxParentData).offset,
    );
  }

  // Compose's Indicator: its width is the full width times the progress, at
  // the start of the content (centered without a label), and its alpha is
  // the progress.
  void _paintIndicator(Canvas canvas, Offset offset) {
    final geometry = _geometry;
    if (geometry == null) return;
    final progress = math.max(0.0, _indicatorProgress.value);
    final alpha = math.min(progress, 1.0);
    if (alpha == 0) return;
    final width = clampDouble(
      geometry.indicatorWidth * progress,
      0,
      geometry.indicatorMaxWidth,
    );
    final double x;
    if (geometry.indicatorCentered) {
      x = (geometry.contentWidth - width) / 2;
    } else {
      x = _isRtl
          ? geometry.contentWidth - _itemHorizontalPadding - width
          : _itemHorizontalPadding;
    }
    final rect = Rect.fromLTWH(
      offset.dx + geometry.contentOffset.dx + x,
      offset.dy + geometry.indicatorTop,
      width,
      geometry.indicatorHeight,
    );
    final paint = Paint()
      ..color = indicatorColor.withValues(alpha: indicatorColor.a * alpha);
    canvas.drawPath(
      const StadiumBorder().getOuterPath(rect, textDirection: textDirection),
      paint,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    // The ink layer covers the item and is on top, so it takes the taps. The
    // icon and label under it are hit too, so that a tap found by them (as
    // in tests: tap(find.text(label))) reaches the item without a warning.
    var isHit = false;
    for (final child in [_inkLayer, _icon, _label]) {
      if (child == null) continue;
      final parentData = child.parentData! as BoxParentData;
      isHit =
          result.addWithPaintOffset(
            offset: parentData.offset,
            position: position,
            hitTest: (result, transformed) =>
                child.hitTest(result, position: transformed),
          ) ||
          isHit;
    }
    return isHit;
  }
}
