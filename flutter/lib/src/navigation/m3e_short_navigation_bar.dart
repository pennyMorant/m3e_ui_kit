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
 * Modified for m3e_ui_kit: a Dart port of androidx.compose.material3 1.5.0
 * ShortNavigationBar.kt and NavigationItem.kt (the parts ShortNavigationBar
 * uses), with the values of the tokens files NavigationBarTokens.kt,
 * NavigationBarVerticalItemTokens.kt and NavigationBarHorizontalItemTokens.kt
 * inlined, and the expressive motion scheme's springs.
 */

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// How [M3EShortNavigationBar] lays out its items. Mirrors Compose's
/// `ShortNavigationBarArrangement`.
enum M3EShortNavigationBarArrangement {
  /// The items share the bar's width equally.
  ///
  /// Recommended for small width screens, with three to five items whose
  /// icons sit on top of their labels.
  equalWeight,

  /// The items are grouped in the center of the bar. With three to six items,
  /// they take 60% (3 items) to 90% (6 items) of the bar's width.
  ///
  /// Recommended for medium width screens, with items whose icons sit at the
  /// start of their labels.
  centered,
}

/// Where a navigation item's icon sits relative to its label. Mirrors
/// Compose's `NavigationItemIconPosition`.
enum M3ENavigationItemIconPosition {
  /// The icon is above the label.
  top,

  /// The icon is at the start of the label.
  start,
}

/// The colors of a navigation item in its different states. Mirrors Compose's
/// `NavigationItemColors`.
@immutable
class M3ENavigationItemColors {
  const M3ENavigationItemColors({
    required this.selectedIconColor,
    required this.selectedTextColorTopIconPosition,
    required this.selectedTextColorStartIconPosition,
    required this.selectedIndicatorColor,
    required this.unselectedIconColor,
    required this.unselectedTextColor,
    required this.disabledIconColor,
    required this.disabledTextColor,
  });

  /// The icon's color when the item is selected.
  final Color selectedIconColor;

  /// The label's color when the item is selected and its icon is on top.
  final Color selectedTextColorTopIconPosition;

  /// The label's color when the item is selected and its icon is at the
  /// start.
  final Color selectedTextColorStartIconPosition;

  /// The indicator's color when the item is selected.
  final Color selectedIndicatorColor;

  /// The icon's color when the item is not selected.
  final Color unselectedIconColor;

  /// The label's color when the item is not selected.
  final Color unselectedTextColor;

  /// The icon's color when the item is disabled.
  final Color disabledIconColor;

  /// The label's color when the item is disabled.
  final Color disabledTextColor;

  /// The icon's color for the given state.
  Color iconColor({required bool selected, required bool enabled}) {
    if (!enabled) return disabledIconColor;
    return selected ? selectedIconColor : unselectedIconColor;
  }

  /// The label's color for the given state.
  Color textColor({
    required bool selected,
    required bool enabled,
    bool isIconPositionTop = true,
  }) {
    if (!enabled) return disabledTextColor;
    if (!selected) return unselectedTextColor;
    return isIconPositionTop
        ? selectedTextColorTopIconPosition
        : selectedTextColorStartIconPosition;
  }

  M3ENavigationItemColors copyWith({
    Color? selectedIconColor,
    Color? selectedTextColorTopIconPosition,
    Color? selectedTextColorStartIconPosition,
    Color? selectedIndicatorColor,
    Color? unselectedIconColor,
    Color? unselectedTextColor,
    Color? disabledIconColor,
    Color? disabledTextColor,
  }) {
    return M3ENavigationItemColors(
      selectedIconColor: selectedIconColor ?? this.selectedIconColor,
      selectedTextColorTopIconPosition:
          selectedTextColorTopIconPosition ??
          this.selectedTextColorTopIconPosition,
      selectedTextColorStartIconPosition:
          selectedTextColorStartIconPosition ??
          this.selectedTextColorStartIconPosition,
      selectedIndicatorColor:
          selectedIndicatorColor ?? this.selectedIndicatorColor,
      unselectedIconColor: unselectedIconColor ?? this.unselectedIconColor,
      unselectedTextColor: unselectedTextColor ?? this.unselectedTextColor,
      disabledIconColor: disabledIconColor ?? this.disabledIconColor,
      disabledTextColor: disabledTextColor ?? this.disabledTextColor,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3ENavigationItemColors &&
        other.selectedIconColor == selectedIconColor &&
        other.selectedTextColorTopIconPosition ==
            selectedTextColorTopIconPosition &&
        other.selectedTextColorStartIconPosition ==
            selectedTextColorStartIconPosition &&
        other.selectedIndicatorColor == selectedIndicatorColor &&
        other.unselectedIconColor == unselectedIconColor &&
        other.unselectedTextColor == unselectedTextColor &&
        other.disabledIconColor == disabledIconColor &&
        other.disabledTextColor == disabledTextColor;
  }

  @override
  int get hashCode => Object.hash(
    selectedIconColor,
    selectedTextColorTopIconPosition,
    selectedTextColorStartIconPosition,
    selectedIndicatorColor,
    unselectedIconColor,
    unselectedTextColor,
    disabledIconColor,
    disabledTextColor,
  );
}

/// Default values of [M3EShortNavigationBar] and [M3EShortNavigationBarItem],
/// from Compose's `ShortNavigationBarDefaults` and
/// `ShortNavigationBarItemDefaults`.
abstract final class M3EShortNavigationBarDefaults {
  /// `NavigationBarTokens.ContainerHeight`: the bar's minimum height, not
  /// counting the bottom inset.
  static const double containerHeight = 64.0;

  /// Items share the bar's width equally by default.
  static const M3EShortNavigationBarArrangement arrangement =
      M3EShortNavigationBarArrangement.equalWeight;

  /// `NavigationBarTokens.ContainerColor`: surfaceContainer.
  static Color containerColor(ColorScheme scheme) => scheme.surfaceContainer;

  /// The content color Compose's `contentColorFor` gives the default
  /// container color: onSurface.
  static Color contentColor(ColorScheme scheme) => scheme.onSurface;

  /// The item colors from `NavigationBarTokens`.
  static M3ENavigationItemColors itemColors(ColorScheme scheme) {
    return M3ENavigationItemColors(
      selectedIconColor: scheme.onSecondaryContainer,
      selectedTextColorTopIconPosition: scheme.secondary,
      // Compose uses ItemActiveIconColor here until a token exists.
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

// Compose's DisabledAlpha.
const double _disabledAlpha = 0.38;

// Compose's LocalMinimumInteractiveComponentSize default.
const double _minimumInteractiveSize = 48.0;

// NavigationBarVerticalItemTokens (icon on top).
const double _verticalIndicatorWidth = 56.0;
const double _verticalIndicatorHeight = 32.0;
const double _verticalIconSize = 24.0;
const double _verticalContainerBetweenSpace = 6.0;

// NavigationBarHorizontalItemTokens (icon at the start).
const double _horizontalIndicatorHeight = 40.0;
const double _horizontalIconSize = 24.0;
const double _horizontalIndicatorLeadingSpace = 16.0;

// NavigationBarTokens.ItemActiveIndicatorIconLabelSpace.
const double _indicatorIconLabelSpace = 4.0;

// ShortNavigationBar.kt's item paddings.
const double _topIconItemVerticalPadding = _verticalContainerBetweenSpace;
const double _topIconIndicatorVerticalPadding =
    (_verticalIndicatorHeight - _verticalIconSize) / 2;
const double _topIconIndicatorHorizontalPadding =
    (_verticalIndicatorWidth - _verticalIconSize) / 2;
const double _startIconIndicatorVerticalPadding =
    (_horizontalIndicatorHeight - _horizontalIconSize) / 2;
const double _topIconIndicatorToLabelPadding = 4.0;
const double _startIconIndicatorHorizontalPadding =
    _horizontalIndicatorLeadingSpace;
const double _startIconToLabelPadding = _indicatorIconLabelSpace;

// StateTokens: the opacities of the ripple and its state layers.
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

/// Material 3 Expressive short navigation bar: a port of Compose's
/// `ShortNavigationBar`.
///
/// Short navigation bars offer a persistent and convenient way to switch
/// between primary destinations in an app. On small screens, use three to
/// five [M3EShortNavigationBarItem]s with
/// [M3EShortNavigationBarArrangement.equalWeight]. On medium screens, use
/// three to six items with [M3EShortNavigationBarArrangement.centered] and
/// [M3ENavigationItemIconPosition.start].
///
/// The bar is at least [M3EShortNavigationBarDefaults.containerHeight] tall
/// and pads itself for the bottom and side system insets, so put it in
/// [Scaffold.bottomNavigationBar].
class M3EShortNavigationBar extends StatelessWidget {
  const M3EShortNavigationBar({
    super.key,
    required this.children,
    this.containerColor,
    this.contentColor,
    this.windowInsets,
    this.arrangement = M3EShortNavigationBarDefaults.arrangement,
  });

  /// The items of the bar, typically [M3EShortNavigationBarItem]s.
  final List<Widget> children;

  /// The bar's background. Defaults to the color scheme's surfaceContainer.
  /// Use [Colors.transparent] for no color.
  final Color? containerColor;

  /// The color for the content of the bar, used by the items' ripples.
  /// Defaults to the content color for [containerColor] in the color scheme
  /// (onSurface for the default container).
  final Color? contentColor;

  /// The insets the bar pads itself by. Defaults to the left, right and
  /// bottom of [MediaQuery.paddingOf], like Compose's system bar insets.
  final EdgeInsets? windowInsets;

  /// How the items are laid out.
  final M3EShortNavigationBarArrangement arrangement;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background =
        containerColor ?? M3EShortNavigationBarDefaults.containerColor(scheme);
    final foreground =
        contentColor ??
        _contentColorFor(scheme, background) ??
        IconTheme.of(context).color ??
        scheme.onSurface;

    Widget content = _ShortNavigationBarLayout(
      arrangement: arrangement,
      textDirection: Directionality.of(context),
      children: children,
    );
    if (windowInsets == null) {
      content = MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeRight: true,
        removeBottom: true,
        child: content,
      );
    }

    return Material(
      color: background,
      child: Padding(
        padding: windowInsets ?? MediaQuery.paddingOf(context).copyWith(top: 0),
        child: IconTheme.merge(
          data: IconThemeData(color: foreground),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// Compose's `ColorScheme.contentColorFor`, without the deprecated roles.
Color? _contentColorFor(ColorScheme scheme, Color background) {
  final pairs = <(Color, Color)>[
    (scheme.primary, scheme.onPrimary),
    (scheme.secondary, scheme.onSecondary),
    (scheme.tertiary, scheme.onTertiary),
    (scheme.error, scheme.onError),
    (scheme.primaryContainer, scheme.onPrimaryContainer),
    (scheme.secondaryContainer, scheme.onSecondaryContainer),
    (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    (scheme.errorContainer, scheme.onErrorContainer),
    (scheme.inverseSurface, scheme.onInverseSurface),
    (scheme.surface, scheme.onSurface),
    (scheme.surfaceBright, scheme.onSurface),
    (scheme.surfaceContainer, scheme.onSurface),
    (scheme.surfaceContainerHigh, scheme.onSurface),
    (scheme.surfaceContainerHighest, scheme.onSurface),
    (scheme.surfaceContainerLow, scheme.onSurface),
    (scheme.surfaceContainerLowest, scheme.onSurface),
    (scheme.surfaceDim, scheme.onSurface),
    (scheme.primaryFixed, scheme.onPrimaryFixed),
    (scheme.primaryFixedDim, scheme.onPrimaryFixed),
    (scheme.secondaryFixed, scheme.onSecondaryFixed),
    (scheme.secondaryFixedDim, scheme.onSecondaryFixed),
    (scheme.tertiaryFixed, scheme.onTertiaryFixed),
    (scheme.tertiaryFixedDim, scheme.onTertiaryFixed),
  ];
  for (final (container, content) in pairs) {
    if (container == background) return content;
  }
  return null;
}

/// Material 3 Expressive short navigation bar item: a port of Compose's
/// `ShortNavigationBarItem`.
///
/// The whole item is tappable. When [selected], a pill-shaped indicator
/// grows from the center behind the icon on the expressive default spatial
/// spring and fades in with it; the ripple and the hover and focus state
/// layers are drawn inside the indicator's bounds.
///
/// The label is always shown. With [M3ENavigationItemIconPosition.top] the
/// icon sits above the label (for small width screens); with
/// [M3ENavigationItemIconPosition.start] it sits at the start of the label,
/// both inside the indicator (for medium width screens).
class M3EShortNavigationBarItem extends StatefulWidget {
  const M3EShortNavigationBarItem({
    super.key,
    required this.selected,
    required this.onTap,
    required this.icon,
    required this.label,
    this.enabled = true,
    this.iconPosition = M3ENavigationItemIconPosition.top,
    this.colors,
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

  /// When false, the item ignores taps, uses the disabled colors and is
  /// reported as disabled to accessibility services.
  final bool enabled;

  /// Where the icon sits relative to the label.
  final M3ENavigationItemIconPosition iconPosition;

  /// The item's colors. Defaults to
  /// [M3EShortNavigationBarDefaults.itemColors] of the theme's color scheme.
  final M3ENavigationItemColors? colors;

  /// An optional tooltip message. Compose's item has none; this is for apps
  /// that set one on their destinations.
  final String? tooltip;

  @override
  State<M3EShortNavigationBarItem> createState() =>
      _M3EShortNavigationBarItemState();
}

class _M3EShortNavigationBarItemState extends State<M3EShortNavigationBarItem>
    with SingleTickerProviderStateMixin {
  // The indicator's progress: 0 hidden, 1 fully shown. The expressive spring
  // overshoots 1 a little, which widens the indicator past its size.
  late final AnimationController _indicatorProgress =
      AnimationController.unbounded(
        vsync: this,
        value: widget.selected ? 1.0 : 0.0,
      );

  @override
  void didUpdateWidget(M3EShortNavigationBarItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    final target = widget.selected ? 1.0 : 0.0;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _indicatorProgress.value = target;
      return;
    }
    // Compose: animateFloatAsState with MotionSchemeKeyTokens.DefaultSpatial,
    // which keeps the current velocity when the target changes.
    _indicatorProgress.animateWith(
      SpringSimulation(
        Springs.expressiveDefaultSpatial,
        _indicatorProgress.value,
        target,
        _indicatorProgress.velocity,
        snapToEnd: true,
      ),
    );
  }

  @override
  void dispose() {
    _indicatorProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors =
        widget.colors ??
        M3EShortNavigationBarDefaults.itemColors(theme.colorScheme);
    final isIconPositionTop =
        widget.iconPosition == M3ENavigationItemIconPosition.top;
    // Compose's ripple takes LocalContentColor, which the bar sets.
    final rippleColor =
        IconTheme.of(context).color ?? theme.colorScheme.onSurface;

    final label = widget.label;
    Widget item = _NavigationItemLayout(
      indicatorProgress: _indicatorProgress,
      indicatorColor: colors.selectedIndicatorColor,
      indicatorShape: const StadiumBorder(),
      isIconPositionTop: isIconPositionTop,
      indicatorHorizontalPadding: isIconPositionTop
          ? _topIconIndicatorHorizontalPadding
          : _startIconIndicatorHorizontalPadding,
      indicatorVerticalPadding: isIconPositionTop
          ? _topIconIndicatorVerticalPadding
          : _startIconIndicatorVerticalPadding,
      indicatorToLabelVerticalPadding: _topIconIndicatorToLabelPadding,
      startIconToLabelHorizontalPadding: _startIconToLabelPadding,
      topIconItemVerticalPadding: _topIconItemVerticalPadding,
      textDirection: Directionality.of(context),
      icon: IconTheme.merge(
        data: IconThemeData(
          color: colors.iconColor(
            selected: widget.selected,
            enabled: widget.enabled,
          ),
          size: _verticalIconSize,
        ),
        child: widget.icon,
      ),
      label: label == null
          ? null
          : DefaultTextStyle.merge(
              style: (theme.textTheme.labelMedium ?? const TextStyle())
                  .copyWith(
                    color: colors.textColor(
                      selected: widget.selected,
                      enabled: widget.enabled,
                      isIconPositionTop: isIconPositionTop,
                    ),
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
    // into the item's semantics.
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
/// [_RenderNavigationItem] indicator above it.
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
      while (node != null && node is! _RenderNavigationItem) {
        node = node.parent;
      }
      if (node is! _RenderNavigationItem) {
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
// Bar layout: Compose's EqualWeightContentMeasurePolicy and
// CenteredContentMeasurePolicy.
// ---------------------------------------------------------------------------

class _ShortNavigationBarLayout extends MultiChildRenderObjectWidget {
  const _ShortNavigationBarLayout({
    required this.arrangement,
    required this.textDirection,
    required super.children,
  });

  final M3EShortNavigationBarArrangement arrangement;
  final TextDirection textDirection;

  @override
  _RenderShortNavigationBar createRenderObject(BuildContext context) {
    return _RenderShortNavigationBar(
      arrangement: arrangement,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderShortNavigationBar renderObject,
  ) {
    renderObject
      ..arrangement = arrangement
      ..textDirection = textDirection;
  }
}

class _BarParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderShortNavigationBar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BarParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BarParentData> {
  _RenderShortNavigationBar({
    required this._arrangement,
    required this._textDirection,
  });

  M3EShortNavigationBarArrangement get arrangement => _arrangement;
  M3EShortNavigationBarArrangement _arrangement;
  set arrangement(M3EShortNavigationBarArrangement value) {
    if (_arrangement == value) return;
    _arrangement = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BarParentData) {
      child.parentData = _BarParentData();
    }
  }

  List<RenderBox> get _children {
    final result = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    return _children.fold(
      0.0,
      (sum, c) => sum + c.getMinIntrinsicWidth(height),
    );
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return _children.fold(
      0.0,
      (sum, c) => sum + c.getMaxIntrinsicWidth(height),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    final children = _children;
    var height = M3EShortNavigationBarDefaults.containerHeight;
    if (children.isEmpty) return height;
    final count = children.length;
    // The widths the real layout measures heights at.
    final itemWidth = !width.isFinite
        ? width
        : switch (arrangement) {
            M3EShortNavigationBarArrangement.equalWeight => width / count,
            M3EShortNavigationBarArrangement.centered =>
              (width - _centeredContentHorizontalPadding(count, width) * 2) /
                  count,
          };
    for (final child in children) {
      height = math.max(height, child.getMaxIntrinsicHeight(itemWidth));
    }
    return height;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    return _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;
  }

  @override
  void performLayout() {
    final layout = _layout(constraints, ChildLayoutHelper.layoutChild);
    size = layout.size;
    final children = _children;
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      final x = layout.xs[i];
      (child.parentData! as _BarParentData).offset = Offset(
        textDirection == TextDirection.rtl
            ? size.width - x - child.size.width
            : x,
        0,
      );
    }
  }

  ({Size size, List<double> xs}) _layout(
    BoxConstraints incoming,
    ChildLayouter layoutChild,
  ) {
    // Compose: Modifier.defaultMinSize(minHeight = ContainerHeight).
    final constraints = incoming.minHeight == 0
        ? incoming.copyWith(
            minHeight: math.min(
              M3EShortNavigationBarDefaults.containerHeight,
              incoming.maxHeight,
            ),
          )
        : incoming;
    final children = _children;
    var itemHeight = constraints.minHeight;
    final xs = <double>[];

    // If there are no items, the bar is empty.
    if (children.isEmpty) {
      final width = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : constraints.minWidth;
      return (size: constraints.constrain(Size(width, itemHeight)), xs: xs);
    }

    if (!constraints.hasBoundedWidth) {
      // Without a width bound, items are as wide as they want.
      var x = 0.0;
      for (final child in children) {
        final childSize = layoutChild(
          child,
          BoxConstraints.tightFor(height: itemHeight),
        );
        xs.add(x);
        x += childSize.width;
      }
      return (size: constraints.constrain(Size(x, itemHeight)), xs: xs);
    }

    final width = constraints.maxWidth;
    final count = children.length;
    // Compose measures the items with the bar's constraints, which are loose
    // in a Scaffold; Flutter's Scaffold gives a tight width, so only the
    // maximums apply to the items here.
    switch (arrangement) {
      case M3EShortNavigationBarArrangement.equalWeight:
        final itemWidth = width / count;
        for (final child in children) {
          final childHeight = child.getMaxIntrinsicHeight(itemWidth);
          if (itemHeight < childHeight) {
            itemHeight = math.min(childHeight, constraints.maxHeight);
          }
        }
        // Make sure the items have the same width and height.
        var x = 0.0;
        for (final child in children) {
          layoutChild(
            child,
            BoxConstraints.tightFor(width: itemWidth, height: itemHeight),
          );
          xs.add(x);
          x += itemWidth;
        }
      case M3EShortNavigationBarArrangement.centered:
        final itemMaxWidth = width / count;
        var barHorizontalPadding = _centeredContentHorizontalPadding(
          count,
          width,
        );
        final itemMinWidth = (width - barHorizontalPadding * 2) / count;
        // Make sure the items have the same height.
        for (final child in children) {
          final childHeight = child.getMaxIntrinsicHeight(itemMinWidth);
          if (itemHeight < childHeight) {
            itemHeight = math.min(childHeight, constraints.maxHeight);
          }
        }
        final widths = <double>[];
        for (final child in children) {
          var itemWidth = itemMinWidth;
          final childWidth = child.getMaxIntrinsicWidth(constraints.minHeight);
          if (itemWidth < childWidth) {
            // Let an item be wider if needed, up to itemMaxWidth, and shrink
            // the padding so the items stay centered.
            itemWidth = math.min(childWidth, itemMaxWidth);
            barHorizontalPadding -= (itemWidth - itemMinWidth) / 2;
          }
          layoutChild(
            child,
            BoxConstraints.tightFor(width: itemWidth, height: itemHeight),
          );
          widths.add(itemWidth);
        }
        var x = barHorizontalPadding;
        for (final itemWidth in widths) {
          xs.add(x);
          x += itemWidth;
        }
    }
    return (size: constraints.constrain(Size(width, itemHeight)), xs: xs);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}

/// The bar's horizontal padding with centered items: the items take 60% of
/// the bar with 3 items, 70% with 4, 80% with 5 and 90% with 6.
double _centeredContentHorizontalPadding(int itemsCount, double barWidth) {
  if (itemsCount > 6) return 0;
  final paddingPercentage = ((100 - 10 * (itemsCount + 3)) / 2) / 100;
  return (paddingPercentage * barWidth).roundToDouble();
}

// ---------------------------------------------------------------------------
// Item layout: Compose's NavigationItemLayout with
// TopIconOrIconOnlyMeasurePolicy and StartIconMeasurePolicy.
// ---------------------------------------------------------------------------

enum _ItemSlot { icon, label, inkLayer }

class _NavigationItemLayout
    extends SlottedMultiChildRenderObjectWidget<_ItemSlot, RenderBox> {
  const _NavigationItemLayout({
    required this.indicatorProgress,
    required this.indicatorColor,
    required this.indicatorShape,
    required this.isIconPositionTop,
    required this.indicatorHorizontalPadding,
    required this.indicatorVerticalPadding,
    required this.indicatorToLabelVerticalPadding,
    required this.startIconToLabelHorizontalPadding,
    required this.topIconItemVerticalPadding,
    required this.textDirection,
    required this.icon,
    required this.label,
    required this.inkLayer,
  });

  final Animation<double> indicatorProgress;
  final Color indicatorColor;
  final ShapeBorder indicatorShape;
  final bool isIconPositionTop;
  final double indicatorHorizontalPadding;
  final double indicatorVerticalPadding;
  final double indicatorToLabelVerticalPadding;
  final double startIconToLabelHorizontalPadding;
  final double topIconItemVerticalPadding;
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
  _RenderNavigationItem createRenderObject(BuildContext context) {
    return _RenderNavigationItem(
      indicatorProgress: indicatorProgress,
      indicatorColor: indicatorColor,
      indicatorShape: indicatorShape,
      isIconPositionTop: isIconPositionTop,
      indicatorHorizontalPadding: indicatorHorizontalPadding,
      indicatorVerticalPadding: indicatorVerticalPadding,
      indicatorToLabelVerticalPadding: indicatorToLabelVerticalPadding,
      startIconToLabelHorizontalPadding: startIconToLabelHorizontalPadding,
      topIconItemVerticalPadding: topIconItemVerticalPadding,
      textDirection: textDirection,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderNavigationItem renderObject,
  ) {
    renderObject
      ..indicatorProgress = indicatorProgress
      ..indicatorColor = indicatorColor
      ..indicatorShape = indicatorShape
      ..isIconPositionTop = isIconPositionTop
      ..indicatorHorizontalPadding = indicatorHorizontalPadding
      ..indicatorVerticalPadding = indicatorVerticalPadding
      ..indicatorToLabelVerticalPadding = indicatorToLabelVerticalPadding
      ..startIconToLabelHorizontalPadding = startIconToLabelHorizontalPadding
      ..topIconItemVerticalPadding = topIconItemVerticalPadding
      ..textDirection = textDirection;
  }
}

/// Where the parts of an item go, for a given size of the item.
class _ItemGeometry {
  const _ItemGeometry({
    required this.size,
    required this.iconOffset,
    required this.labelOffset,
    required this.rippleRect,
    required this.indicatorWidth,
    required this.indicatorMaxWidth,
  });

  final Size size;
  final Offset iconOffset;
  final Offset labelOffset;

  /// The indicator's bounds at full size, where the ink is drawn.
  final Rect rippleRect;

  /// The indicator's unconstrained full width; the animated width is this
  /// times the progress, at most [indicatorMaxWidth].
  final double indicatorWidth;
  final double indicatorMaxWidth;
}

class _RenderNavigationItem extends RenderBox
    with SlottedContainerRenderObjectMixin<_ItemSlot, RenderBox> {
  _RenderNavigationItem({
    required this._indicatorProgress,
    required this._indicatorColor,
    required this._indicatorShape,
    required this._isIconPositionTop,
    required this._indicatorHorizontalPadding,
    required this._indicatorVerticalPadding,
    required this._indicatorToLabelVerticalPadding,
    required this._startIconToLabelHorizontalPadding,
    required this._topIconItemVerticalPadding,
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

  Color get indicatorColor => _indicatorColor;
  Color _indicatorColor;
  set indicatorColor(Color value) {
    if (_indicatorColor == value) return;
    _indicatorColor = value;
    markNeedsPaint();
  }

  ShapeBorder get indicatorShape => _indicatorShape;
  ShapeBorder _indicatorShape;
  set indicatorShape(ShapeBorder value) {
    if (_indicatorShape == value) return;
    _indicatorShape = value;
    markNeedsPaint();
  }

  bool get isIconPositionTop => _isIconPositionTop;
  bool _isIconPositionTop;
  set isIconPositionTop(bool value) {
    if (_isIconPositionTop == value) return;
    _isIconPositionTop = value;
    markNeedsLayout();
  }

  double get indicatorHorizontalPadding => _indicatorHorizontalPadding;
  double _indicatorHorizontalPadding;
  set indicatorHorizontalPadding(double value) {
    if (_indicatorHorizontalPadding == value) return;
    _indicatorHorizontalPadding = value;
    markNeedsLayout();
  }

  double get indicatorVerticalPadding => _indicatorVerticalPadding;
  double _indicatorVerticalPadding;
  set indicatorVerticalPadding(double value) {
    if (_indicatorVerticalPadding == value) return;
    _indicatorVerticalPadding = value;
    markNeedsLayout();
  }

  double get indicatorToLabelVerticalPadding =>
      _indicatorToLabelVerticalPadding;
  double _indicatorToLabelVerticalPadding;
  set indicatorToLabelVerticalPadding(double value) {
    if (_indicatorToLabelVerticalPadding == value) return;
    _indicatorToLabelVerticalPadding = value;
    markNeedsLayout();
  }

  double get startIconToLabelHorizontalPadding =>
      _startIconToLabelHorizontalPadding;
  double _startIconToLabelHorizontalPadding;
  set startIconToLabelHorizontalPadding(double value) {
    if (_startIconToLabelHorizontalPadding == value) return;
    _startIconToLabelHorizontalPadding = value;
    markNeedsLayout();
  }

  double get topIconItemVerticalPadding => _topIconItemVerticalPadding;
  double _topIconItemVerticalPadding;
  set topIconItemVerticalPadding(double value) {
    if (_topIconItemVerticalPadding == value) return;
    _topIconItemVerticalPadding = value;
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

  // Compose lays out an item without a label like one with its icon on top.
  bool get _usesTopIconPolicy => _label == null || isIconPositionTop;

  _ItemGeometry? _geometry;

  /// The indicator's full-size bounds, where the ripple and the state layers
  /// are drawn.
  Rect get rippleRect => _geometry?.rippleRect ?? Offset.zero & size;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _indicatorProgress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _indicatorProgress.removeListener(markNeedsPaint);
    super.detach();
  }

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

  // Compose: TopIconOrIconOnlyMeasurePolicy.maxIntrinsicHeight and
  // StartIconMeasurePolicy.maxIntrinsicHeight, then defaultMinSize.
  @override
  double computeMaxIntrinsicHeight(double width) {
    final icon = _icon;
    final label = _label;
    final iconHeight = icon?.getMaxIntrinsicHeight(width) ?? 0;
    final labelHeight = label?.getMaxIntrinsicHeight(width) ?? 0;
    final double height;
    if (_usesTopIconPolicy) {
      height =
          iconHeight +
          labelHeight +
          topIconItemVerticalPadding * 2 +
          indicatorVerticalPadding * 2 +
          indicatorToLabelVerticalPadding;
    } else {
      height = math.max(iconHeight, labelHeight) + indicatorVerticalPadding * 2;
    }
    return math.max(height, _minimumInteractiveSize);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  // Compose: StartIconMeasurePolicy.maxIntrinsicWidth, or the measured width
  // of TopIconOrIconOnlyMeasurePolicy, then defaultMinSize.
  @override
  double computeMaxIntrinsicWidth(double height) {
    final iconWidth = _icon?.getMaxIntrinsicWidth(height) ?? 0;
    final labelWidth = _label?.getMaxIntrinsicWidth(height) ?? 0;
    return math.max(
      _intrinsicWidth(iconWidth, labelWidth),
      _minimumInteractiveSize,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    final iconWidth = _icon?.getMinIntrinsicWidth(height) ?? 0;
    final labelWidth = _label?.getMinIntrinsicWidth(height) ?? 0;
    return math.max(
      _intrinsicWidth(iconWidth, labelWidth),
      _minimumInteractiveSize,
    );
  }

  double _intrinsicWidth(double iconWidth, double labelWidth) {
    if (_usesTopIconPolicy) {
      return math.max(labelWidth, iconWidth + indicatorHorizontalPadding * 2);
    }
    return iconWidth +
        labelWidth +
        indicatorHorizontalPadding * 2 +
        startIconToLabelHorizontalPadding;
  }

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
    if (icon != null) _place(icon, geometry.iconOffset);
    final label = _label;
    if (label != null) _place(label, geometry.labelOffset);
    final inkLayer = _inkLayer;
    if (inkLayer != null) {
      inkLayer.layout(BoxConstraints.tight(size));
      (inkLayer.parentData! as BoxParentData).offset = Offset.zero;
    }
  }

  // Compose's placeRelative: mirrored for right-to-left.
  void _place(RenderBox child, Offset offset) {
    (child.parentData! as BoxParentData).offset =
        textDirection == TextDirection.rtl
        ? Offset(size.width - offset.dx - child.size.width, offset.dy)
        : offset;
  }

  _ItemGeometry _computeGeometry(
    BoxConstraints incoming,
    ChildLayouter layoutChild,
  ) {
    final constraints = _withDefaultMinSize(incoming);
    final loose = constraints.loosen();
    final icon = _icon;
    final label = _label;

    if (_usesTopIconPolicy) {
      // When measuring the icon, account for the indicator around it.
      final iconSize = icon == null
          ? Size.zero
          : layoutChild(
              icon,
              loose.deflate(
                EdgeInsets.symmetric(
                  horizontal: indicatorHorizontalPadding,
                  vertical: indicatorVerticalPadding,
                ),
              ),
            );
      final indicatorWidth = iconSize.width + indicatorHorizontalPadding * 2;
      final ripple = loose.constrain(
        Size(indicatorWidth, iconSize.height + indicatorVerticalPadding * 2),
      );

      if (label == null) {
        // Compose's placeIcon: everything centered.
        final size = constraints.constrain(ripple);
        final rippleRect = Rect.fromLTWH(
          (size.width - ripple.width) / 2,
          (size.height - ripple.height) / 2,
          ripple.width,
          ripple.height,
        );
        return _ItemGeometry(
          size: size,
          iconOffset: Offset(
            (size.width - iconSize.width) / 2,
            (size.height - iconSize.height) / 2,
          ),
          labelOffset: Offset.zero,
          rippleRect: rippleRect,
          indicatorWidth: indicatorWidth,
          indicatorMaxWidth: loose.maxWidth,
        );
      }

      // When measuring the label, account for the indicator and the padding
      // between the indicator and the label.
      final labelSize = layoutChild(
        label,
        loose.copyWith(
          maxHeight: math.max(
            0.0,
            loose.maxHeight - ripple.height - indicatorToLabelVerticalPadding,
          ),
        ),
      );

      // Compose's placeLabelAndTopIcon.
      final width = constraints.constrainWidth(
        math.max(labelSize.width, ripple.width),
      );
      final contentHeight =
          ripple.height + indicatorToLabelVerticalPadding + labelSize.height;
      final height = constraints.constrainHeight(
        contentHeight + topIconItemVerticalPadding * 2,
      );
      final iconY = topIconItemVerticalPadding + indicatorVerticalPadding;
      final indicatorY = iconY - indicatorVerticalPadding;
      // The label sits a fixed padding below the icon.
      final labelY =
          iconY +
          iconSize.height +
          indicatorVerticalPadding +
          indicatorToLabelVerticalPadding;
      return _ItemGeometry(
        size: Size(width, height),
        iconOffset: Offset((width - iconSize.width) / 2, iconY),
        labelOffset: Offset((width - labelSize.width) / 2, labelY),
        rippleRect: Rect.fromLTWH(
          (width - ripple.width) / 2,
          indicatorY,
          ripple.width,
          ripple.height,
        ),
        indicatorWidth: indicatorWidth,
        indicatorMaxWidth: loose.maxWidth,
      );
    }

    // Compose's StartIconMeasurePolicy.
    final iconSize = icon == null ? Size.zero : layoutChild(icon, loose);
    // When measuring the label, account for the icon and the padding between
    // the icon and the label.
    final labelSize = layoutChild(
      label!,
      loose.copyWith(
        maxWidth: math.max(
          0.0,
          loose.maxWidth - iconSize.width - startIconToLabelHorizontalPadding,
        ),
      ),
    );
    final indicatorWidth =
        iconSize.width +
        labelSize.width +
        startIconToLabelHorizontalPadding +
        indicatorHorizontalPadding * 2;
    final ripple = loose.constrain(
      Size(
        indicatorWidth,
        math.max(iconSize.height, labelSize.height) +
            indicatorVerticalPadding * 2,
      ),
    );

    // Compose's placeLabelAndStartIcon.
    final size = constraints.constrain(ripple);
    final contentWidth =
        iconSize.width + startIconToLabelHorizontalPadding + labelSize.width;
    final iconX = (size.width - contentWidth) / 2;
    return _ItemGeometry(
      size: size,
      iconOffset: Offset(iconX, (size.height - iconSize.height) / 2),
      labelOffset: Offset(
        iconX + iconSize.width + startIconToLabelHorizontalPadding,
        (size.height - labelSize.height) / 2,
      ),
      rippleRect: Rect.fromLTWH(
        (size.width - ripple.width) / 2,
        (size.height - ripple.height) / 2,
        ripple.width,
        ripple.height,
      ),
      indicatorWidth: indicatorWidth,
      indicatorMaxWidth: loose.maxWidth,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    _paintIndicator(context.canvas, offset);
    // Compose's order: indicator, label, icon, then the ripple on top.
    for (final child in [_label, _icon, _inkLayer]) {
      if (child == null) continue;
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  // Compose's Indicator: its width is the full width times the progress,
  // centered, and its alpha is the progress.
  void _paintIndicator(Canvas canvas, Offset offset) {
    final geometry = _geometry;
    if (geometry == null) return;
    final progress = math.max(0.0, _indicatorProgress.value);
    final alpha = math.min(progress, 1.0);
    if (alpha == 0) return;
    final ripple = geometry.rippleRect;
    final width = math.min(
      geometry.indicatorWidth * progress,
      geometry.indicatorMaxWidth,
    );
    final rect = Rect.fromLTWH(
      offset.dx + (size.width - width) / 2,
      offset.dy + ripple.top,
      width,
      ripple.height,
    );
    final paint = Paint()
      ..color = indicatorColor.withValues(alpha: indicatorColor.a * alpha);
    canvas.drawPath(
      indicatorShape.getOuterPath(rect, textDirection: textDirection),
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
