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
 * Modified for m3e_ui_kit: a Dart port of FloatingActionButtonMenu.kt from
 * androidx.compose.material3 1.5.0 (FloatingActionButtonMenu,
 * FloatingActionButtonMenuItem, ToggleFloatingActionButton and
 * ToggleFloatingActionButtonDefaults). The tokens it reads and the springs
 * of MotionScheme.expressive() are inlined, Compose's Oklab color lerp is
 * ported with it, and the widgets jump to their end state when the platform
 * asks for reduced motion.
 */

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

// FabBaselineTokens, FabMediumTokens, FabLargeTokens, FabMenuBaselineTokens,
// FabPrimaryContainerTokens and ElevationTokens, as the source file uses them.
const double _fabInitialSize = 56; // FabBaselineTokens.ContainerHeight
const double _fabInitialCornerRadius = 16;
const double _fabInitialIconSize = 24; // FabBaselineTokens.IconSize
const double _fabMediumInitialSize = 80; // FabMediumTokens.ContainerHeight
const double _fabMediumInitialCornerRadius = 20;
const double _fabMediumInitialIconSize = 28; // FabMediumTokens.IconSize
const double _fabLargeInitialSize = 96; // FabLargeTokens.ContainerHeight
const double _fabLargeInitialCornerRadius = 28;
// Upstream: "TODO: FabLargeTokens.IconSize is incorrect" (the token is 32).
const double _fabLargeInitialIconSize = 36;
// FabMenuBaselineTokens.CloseButtonContainerHeight
const double _fabFinalSize = 56;
const double _fabFinalCornerRadius = _fabFinalSize / 2;
const double _fabFinalIconSize = 20; // CloseButtonIconSize
// FabPrimaryContainerTokens.ContainerElevation = ElevationTokens.Level3
const double _fabShadowElevation = 6;
const double _fabMenuPaddingHorizontal = 16;
const double _fabMenuPaddingBottom = 8; // CloseButtonBetweenSpace
const double _fabMenuButtonPaddingBottom = 16;
const double _fabMenuItemMinWidth = 56; // ListItemContainerHeight
const double _fabMenuItemHeight = 56; // ListItemContainerHeight
const double _fabMenuItemSpacingVertical = 4; // ListItemBetweenSpace
const double _fabMenuItemContentPaddingStart = 24; // ListItemLeadingSpace
const double _fabMenuItemContentPaddingEnd = 24; // ListItemTrailingSpace
const double _fabMenuItemContentSpacingHorizontal = 8; // ListItemIconLabelSpace
// Compose's Icon default size (FabMenuBaselineTokens.ListItemIconSize).
const double _fabMenuItemIconSize = 24;

// RippleDefaults.RippleAlpha (StateTokens).
const double _pressedStateLayerOpacity = 0.1;
const double _focusStateLayerOpacity = 0.1;
const double _hoverStateLayerOpacity = 0.08;

// MotionSchemeKeyTokens resolved by MotionScheme.expressive().
const SpringDescription _fastSpatialSpring = Springs.expressiveFastSpatial;
const SpringDescription _fastEffectsSpring = Springs.expressiveFastEffects;
const SpringDescription _slowEffectsSpring = Springs.expressiveSlowEffects;

/// Compose's `Spring.DefaultDisplacementThreshold`, where the source file's
/// Float springs end.
const double _defaultVisibilityThreshold = 0.01;

/// Springs [controller] to [target], from [from] (by default its value) with
/// its current velocity, as a retargeted Compose `Animatable` does.
///
/// Compose ends a spring once it is within its visibility threshold of the
/// target and snaps it there. This ends once the displacement and the
/// velocity (scaled by the spring's natural frequency) are both within
/// [visibilityThreshold], and snaps.
void _animateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double visibilityThreshold = _defaultVisibilityThreshold,
  double? from,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  controller.animateWith(
    SpringSimulation(
      spring,
      from ?? controller.value,
      target,
      controller.velocity,
      tolerance: Tolerance(
        distance: visibilityThreshold,
        velocity: visibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// Compose's `lerp(Dp, Dp, Float)`, which does not clamp [fraction].
double _lerpDouble(double start, double stop, double fraction) =>
    start + (stop - start) * fraction;

double _alignHorizontally(
  CrossAxisAlignment alignment,
  double size,
  double space,
  TextDirection textDirection,
) {
  final free = space - size;
  return switch (alignment) {
    CrossAxisAlignment.start => textDirection == TextDirection.ltr ? 0 : free,
    CrossAxisAlignment.end => textDirection == TextDirection.ltr ? free : 0,
    _ => free / 2,
  };
}

// ---------------------------------------------------------------------------
// FloatingActionButtonMenu
// ---------------------------------------------------------------------------

/// Material 3 Expressive FAB menu: [children] (typically [M3EFabMenuItem]s)
/// open above [button] (typically an [M3EToggleFab]) when [expanded].
///
/// Port of Compose's `FloatingActionButtonMenu`. It keeps Material's FAB
/// margins itself: 16dp at both sides and 16dp below [button]. The items end
/// 8dp above the button, 4dp apart, aligned by [horizontalAlignment]. When
/// [expanded] changes, they are shown one at a time from the bottom item up,
/// and hidden from the top item down, on the expressive slow-effects spring;
/// each item then springs its own width and opacity. If they do not fit,
/// they scroll.
///
/// Place it at the bottom end of the screen over the content, with no margin
/// of its own: for example as the last child of a [Stack] that fills the
/// screen, in an [Align] with [AlignmentDirectional.bottomEnd] (inside a
/// [SafeArea] to keep clear of the system bars). Do not use
/// [Scaffold.floatingActionButton]: it adds its own 16dp margin around the
/// menu.
class M3EFabMenu extends StatefulWidget {
  const M3EFabMenu({
    super.key,
    required this.expanded,
    required this.button,
    this.horizontalAlignment = CrossAxisAlignment.end,
    required this.children,
  }) : assert(
         horizontalAlignment == CrossAxisAlignment.start ||
             horizontalAlignment == CrossAxisAlignment.center ||
             horizontalAlignment == CrossAxisAlignment.end,
         'horizontalAlignment must be start, center or end',
       );

  /// Whether the menu items are shown.
  final bool expanded;

  /// The button that toggles [expanded], typically an [M3EToggleFab].
  final Widget button;

  /// Horizontal alignment of the items and the button, in reading direction.
  final CrossAxisAlignment horizontalAlignment;

  /// The menu items, top first; typically [M3EFabMenuItem]s.
  final List<Widget> children;

  @override
  State<M3EFabMenu> createState() => _M3EFabMenuState();
}

class _M3EFabMenuState extends State<M3EFabMenu>
    with SingleTickerProviderStateMixin {
  /// Compose's `staggerAnim`, an Int animation of how many items, counted
  /// from the bottom, are shown. Compose's Int converter truncates, so the
  /// count is this value truncated.
  late final AnimationController _stagger;
  late double _staggerTarget;
  int _builtVisibleCount = 0;

  /// Whether each item is placed (its alpha is not 0), reported by the item.
  /// The items column collapses to zero height when none is.
  List<ValueNotifier<bool>> _itemPlaced = const [];

  /// The button's height, which the menu's layout reports to the items
  /// column for its bottom padding: Compose's `buttonHeight` state.
  final ValueNotifier<double> _buttonHeight = ValueNotifier<double>(0);

  final FocusNode _itemsFocusNode = FocusNode(
    debugLabel: 'M3EFabMenu items',
    canRequestFocus: false,
    skipTraversal: true,
  );

  int get _itemCount => widget.children.length;

  @override
  void initState() {
    super.initState();
    _staggerTarget = widget.expanded ? _itemCount.toDouble() : 0;
    _stagger = AnimationController.unbounded(vsync: this, value: _staggerTarget)
      ..addListener(_onStaggerTick);
    _syncItemSlots();
  }

  @override
  void didUpdateWidget(covariant M3EFabMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncItemSlots();
    // A slot whose child is replaced by another kind of widget starts over
    // as placed: a new item reports its own state, and a child that is not
    // an item counts as placed.
    final shared = math.min(oldWidget.children.length, widget.children.length);
    for (var i = 0; i < shared; i++) {
      if (!Widget.canUpdate(oldWidget.children[i], widget.children[i])) {
        _itemPlaced[i].value = true;
      }
    }
    final target = widget.expanded ? _itemCount.toDouble() : 0.0;
    if (target == _staggerTarget) return;
    _staggerTarget = target;
    if (MediaQuery.disableAnimationsOf(context)) {
      _stagger.value = target;
    } else {
      // An Animatable<Int> restarts from its Int value, with its velocity.
      // The visibility threshold of 1 shows the last item without waiting
      // for the spring to settle, as upstream.
      _animateSpring(
        _stagger,
        target,
        _slowEffectsSpring,
        visibilityThreshold: 1,
        from: _stagger.value.truncateToDouble(),
      );
    }
  }

  @override
  void dispose() {
    _stagger.dispose();
    _itemsFocusNode.dispose();
    _buttonHeight.dispose();
    for (final placed in _itemPlaced) {
      placed.dispose();
    }
    super.dispose();
  }

  void _syncItemSlots() {
    final count = _itemCount;
    if (_itemPlaced.length == count) return;
    for (var i = count; i < _itemPlaced.length; i++) {
      _itemPlaced[i].dispose();
    }
    _itemPlaced = [
      for (var i = 0; i < count; i++)
        i < _itemPlaced.length ? _itemPlaced[i] : ValueNotifier<bool>(true),
    ];
  }

  int _visibleCount() => _stagger.value.truncate().clamp(0, _itemCount);

  void _onStaggerTick() {
    if (_visibleCount() != _builtVisibleCount) setState(() {});
  }

  /// For keyboard a11y, focus goes from the button to the top item.
  KeyEventResult _onButtonKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.expanded || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final forward =
        (key == LogicalKeyboardKey.tab &&
            !HardwareKeyboard.instance.isShiftPressed) ||
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.numpad2;
    if (!forward) return KeyEventResult.ignored;
    FocusNode? top;
    for (final candidate in _itemsFocusNode.traversalDescendants) {
      if (top == null || candidate.rect.top < top.rect.top) top = candidate;
    }
    top?.requestFocus();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final count = _itemCount;
    final visibleCount = _visibleCount();
    _builtVisibleCount = visibleCount;
    final textDirection = Directionality.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _fabMenuPaddingHorizontal,
      ),
      child: _FabMenuLayout(
        horizontalAlignment: widget.horizontalAlignment,
        textDirection: textDirection,
        buttonHeight: _buttonHeight,
        children: [
          Focus(
            focusNode: _itemsFocusNode,
            child: SingleChildScrollView(
              primary: false,
              // Only the items take taps: the gaps between them and the space
              // beside shorter ones pass to the content below, as upstream
              // (whose column has no pointer input unless it scrolls).
              hitTestBehavior: HitTestBehavior.deferToChild,
              physics: widget.expanded
                  ? null
                  : const NeverScrollableScrollPhysics(),
              child: _FabMenuItemColumn(
                horizontalAlignment: widget.horizontalAlignment,
                textDirection: textDirection,
                itemPlaced: _itemPlaced,
                buttonHeight: _buttonHeight,
                children: [
                  for (var i = 0; i < count; i++)
                    _FabMenuItemScope(
                      // Compose's MenuItemRuler: the stagger reveals items
                      // from the bottom one up.
                      visible: i >= count - visibleCount,
                      horizontalAlignment: widget.horizontalAlignment,
                      placed: _itemPlaced[i],
                      child: widget.children[i],
                    ),
                ],
              ),
            ),
          ),
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onButtonKeyEvent,
            child: widget.button,
          ),
        ],
      ),
    );
  }
}

/// What [M3EFabMenu] tells each of its items.
class _FabMenuItemScope extends InheritedWidget {
  const _FabMenuItemScope({
    required this.visible,
    required this.horizontalAlignment,
    required this.placed,
    required super.child,
  });

  /// Whether the stagger animation has reached this item.
  final bool visible;

  final CrossAxisAlignment horizontalAlignment;

  /// Where the item reports whether its alpha is not 0.
  final ValueNotifier<bool> placed;

  static _FabMenuItemScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FabMenuItemScope>();

  @override
  bool updateShouldNotify(_FabMenuItemScope oldWidget) =>
      visible != oldWidget.visible ||
      horizontalAlignment != oldWidget.horizontalAlignment ||
      placed != oldWidget.placed;
}

/// The menu's own layout: the items column on top, the button over its
/// bottom.
class _FabMenuLayout extends MultiChildRenderObjectWidget {
  const _FabMenuLayout({
    required this.horizontalAlignment,
    required this.textDirection,
    required this.buttonHeight,
    required super.children,
  });

  final CrossAxisAlignment horizontalAlignment;
  final TextDirection textDirection;
  final ValueNotifier<double> buttonHeight;

  @override
  _RenderFabMenu createRenderObject(BuildContext context) => _RenderFabMenu(
    horizontalAlignment: horizontalAlignment,
    textDirection: textDirection,
    buttonHeight: buttonHeight,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderFabMenu renderObject) {
    renderObject
      ..horizontalAlignment = horizontalAlignment
      ..textDirection = textDirection
      ..buttonHeight = buttonHeight;
  }
}

class _FabMenuParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFabMenu extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FabMenuParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FabMenuParentData> {
  _RenderFabMenu({
    required this._horizontalAlignment,
    required this._textDirection,
    required this.buttonHeight,
  });

  /// Where the menu reports its button's height to the items column.
  ValueNotifier<double> buttonHeight;

  CrossAxisAlignment get horizontalAlignment => _horizontalAlignment;
  CrossAxisAlignment _horizontalAlignment;
  set horizontalAlignment(CrossAxisAlignment value) {
    if (value == _horizontalAlignment) return;
    _horizontalAlignment = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FabMenuParentData) {
      child.parentData = _FabMenuParentData();
    }
  }

  /// The menu's content size (before [constraints] apply their minimum).
  ///
  /// Upstream measures the button after the items and gives the items its
  /// height from the previous pass; a real layout here lays the button out
  /// first and gives the items its height in the same pass. A dry layout
  /// can't report it, so it uses the last one, as upstream would.
  ({double width, double height}) _measure(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    bool dry = false,
  }) {
    final items = firstChild!;
    final button = childAfter(items)!;

    final buttonSize = layoutChild(button, constraints);
    if (!dry && buttonHeight.value != buttonSize.height) {
      // Marks the items column for layout, which it is about to get.
      invokeLayoutCallback<BoxConstraints>((_) {
        buttonHeight.value = buttonSize.height;
      });
    }
    // The items column, the button's height and its paddings below the
    // items included, scrolls under the button as upstream's does, and is
    // zero high when no item is placed.
    final itemsSize = layoutChild(items, constraints.copyWith(minHeight: 0));
    return (
      width: math.min(
        math.max(buttonSize.width, itemsSize.width),
        constraints.maxWidth,
      ),
      height: math.min(
        math.max(
          buttonSize.height + _fabMenuButtonPaddingBottom,
          itemsSize.height,
        ),
        constraints.maxHeight,
      ),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(double.infinity),
    childAfter(firstChild!)!.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    firstChild!.getMaxIntrinsicWidth(double.infinity),
    childAfter(firstChild!)!.getMaxIntrinsicWidth(double.infinity),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    childAfter(firstChild!)!.getMaxIntrinsicHeight(width) +
        _fabMenuButtonPaddingBottom,
    firstChild!.getMaxIntrinsicHeight(width),
  );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final measured = _measure(
      constraints,
      ChildLayoutHelper.dryLayoutChild,
      dry: true,
    );
    return constraints.constrain(Size(measured.width, measured.height));
  }

  @override
  void performLayout() {
    final items = firstChild!;
    final button = childAfter(items)!;
    final (:width, :height) = _measure(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    final buttonHeight = button.size.height;
    size = constraints.constrain(Size(width, height));
    // Compose centres a layout smaller than its minimum constraints.
    final origin = Offset((size.width - width) / 2, (size.height - height) / 2);

    (items.parentData! as _FabMenuParentData).offset =
        origin +
        Offset(
          _alignHorizontally(
            horizontalAlignment,
            items.size.width,
            width,
            textDirection,
          ),
          0,
        );
    (button.parentData! as _FabMenuParentData).offset =
        origin +
        Offset(
          _alignHorizontally(
            horizontalAlignment,
            button.size.width,
            width,
            textDirection,
          ),
          height - buttonHeight - _fabMenuButtonPaddingBottom,
        );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Compose's `FloatingActionButtonMenuItemColumn`.
class _FabMenuItemColumn extends MultiChildRenderObjectWidget {
  const _FabMenuItemColumn({
    required this.horizontalAlignment,
    required this.textDirection,
    required this.itemPlaced,
    required this.buttonHeight,
    required super.children,
  });

  final CrossAxisAlignment horizontalAlignment;
  final TextDirection textDirection;
  final List<ValueListenable<bool>> itemPlaced;
  final ValueListenable<double> buttonHeight;

  @override
  _RenderFabMenuItemColumn createRenderObject(BuildContext context) =>
      _RenderFabMenuItemColumn(
        horizontalAlignment: horizontalAlignment,
        textDirection: textDirection,
        itemPlaced: itemPlaced,
        buttonHeight: buttonHeight,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFabMenuItemColumn renderObject,
  ) {
    renderObject
      ..horizontalAlignment = horizontalAlignment
      ..textDirection = textDirection
      ..itemPlaced = itemPlaced
      ..buttonHeight = buttonHeight;
  }
}

class _FabMenuItemParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderFabMenuItemColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FabMenuItemParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FabMenuItemParentData> {
  _RenderFabMenuItemColumn({
    required this._horizontalAlignment,
    required this._textDirection,
    required List<ValueListenable<bool>> itemPlaced,
    required this._buttonHeight,
  }) : _itemPlaced = itemPlaced,
       _itemPlacedListenable = Listenable.merge(itemPlaced);

  /// The menu button's height, for the bottom padding.
  ValueListenable<double> get buttonHeight => _buttonHeight;
  ValueListenable<double> _buttonHeight;
  set buttonHeight(ValueListenable<double> value) {
    if (value == _buttonHeight) return;
    if (attached) _buttonHeight.removeListener(markNeedsLayout);
    _buttonHeight = value;
    if (attached) _buttonHeight.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  CrossAxisAlignment get horizontalAlignment => _horizontalAlignment;
  CrossAxisAlignment _horizontalAlignment;
  set horizontalAlignment(CrossAxisAlignment value) {
    if (value == _horizontalAlignment) return;
    _horizontalAlignment = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  List<ValueListenable<bool>> get itemPlaced => _itemPlaced;
  List<ValueListenable<bool>> _itemPlaced;
  Listenable _itemPlacedListenable;
  set itemPlaced(List<ValueListenable<bool>> value) {
    if (listEquals(value, _itemPlaced)) return;
    if (attached) _itemPlacedListenable.removeListener(markNeedsLayout);
    _itemPlaced = value;
    _itemPlacedListenable = Listenable.merge(value);
    if (attached) _itemPlacedListenable.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _itemPlacedListenable.addListener(markNeedsLayout);
    _buttonHeight.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _itemPlacedListenable.removeListener(markNeedsLayout);
    _buttonHeight.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FabMenuItemParentData) {
      child.parentData = _FabMenuItemParentData();
    }
  }

  bool get _anyPlaced {
    for (var i = 0; i < childCount; i++) {
      // A child that is not an M3EFabMenuItem counts as placed, as upstream.
      if (i >= _itemPlaced.length || _itemPlaced[i].value) return true;
    }
    return false;
  }

  double get _spacing =>
      childCount > 1 ? _fabMenuItemSpacingVertical * (childCount - 1) : 0.0;

  /// The space below the items: the button and its paddings, so that the
  /// items end 8dp above the button, which is 16dp above the bottom.
  double get _bottomPadding => _buttonHeight.value > 0
      ? _buttonHeight.value +
            _fabMenuButtonPaddingBottom +
            _fabMenuPaddingBottom
      : 0.0;

  Size _measure(BoxConstraints constraints, ChildLayouter layoutChild) {
    var width = 0.0;
    var height = 0.0;
    var child = firstChild;
    while (child != null) {
      final childSize = layoutChild(child, constraints);
      width = math.max(width, childSize.width);
      height += childSize.height;
      child = childAfter(child);
    }
    return constraints.constrain(
      Size(width, _anyPlaced ? height + _spacing + _bottomPadding : 0),
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var width = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      width = math.max(width, c.getMinIntrinsicWidth(double.infinity));
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      width = math.max(width, c.getMaxIntrinsicWidth(double.infinity));
    }
    return width;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    if (!_anyPlaced) return 0;
    var height = _spacing + _bottomPadding;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      height += c.getMaxIntrinsicHeight(width);
    }
    return height;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _measure(constraints, ChildLayoutHelper.layoutChild);
    var child = firstChild;

    var y = 0.0;
    while (child != null) {
      final parentData = child.parentData! as _FabMenuItemParentData;
      parentData.offset = Offset(
        _alignHorizontally(
          horizontalAlignment,
          child.size.width,
          size.width,
          textDirection,
        ),
        y,
      );
      y += child.size.height + _fabMenuItemSpacingVertical;
      child = parentData.nextSibling;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // Upstream clips the column to its bounds. The items only leave them
    // when the column has collapsed to zero height.
    if (size.isEmpty) return;
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

// ---------------------------------------------------------------------------
// FloatingActionButtonMenuItem
// ---------------------------------------------------------------------------

/// An item of an [M3EFabMenu]: a 56dp-tall pill with [icon] and [text].
///
/// Port of Compose's `FloatingActionButtonMenuItem`. It is fully rounded,
/// has 24dp start and end padding and 8dp between [icon] and [text] (styled
/// as `titleMedium`), and no shadow. When the menu's stagger reaches it, its
/// width springs open from the menu's alignment side on the expressive
/// fast-spatial spring while its opacity follows the fast-effects spring.
class M3EFabMenuItem extends StatefulWidget {
  const M3EFabMenuItem({
    super.key,
    required this.onPressed,
    required this.text,
    required this.icon,
    this.containerColor,
    this.contentColor,
  });

  /// Called when the item is tapped.
  final VoidCallback onPressed;

  /// The label, typically a [Text].
  final Widget text;

  /// The leading icon, typically an [Icon].
  final Widget icon;

  /// The background color. Defaults to [ColorScheme.primaryContainer].
  final Color? containerColor;

  /// The color of [text] and [icon]. Defaults to the theme's matching "on"
  /// color for [containerColor] (onPrimaryContainer by default), or the
  /// ambient icon color when [containerColor] is not a theme color.
  final Color? contentColor;

  @override
  State<M3EFabMenuItem> createState() => _M3EFabMenuItemState();
}

class _M3EFabMenuItemState extends State<M3EFabMenuItem>
    with TickerProviderStateMixin {
  AnimationController? _widthController;
  AnimationController? _alphaController;
  AnimationController get _width => _widthController!;
  AnimationController get _alpha => _alphaController!;

  bool _target = true;

  /// Compose's `isVisible`: whether the item's alpha is not 0. When it is,
  /// upstream does not place the item, so it neither paints, nor takes
  /// input, focus or semantics.
  bool _placed = true;
  _FabMenuItemScope? _scope;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = _FabMenuItemScope.maybeOf(context);
    final target = scope?.visible ?? true;
    final value = target ? 1.0 : 0.0;
    if (_alphaController == null) {
      // The first placement starts at the target, without animating.
      _widthController = AnimationController.unbounded(
        vsync: this,
        value: value,
      );
      _alphaController = AnimationController.unbounded(
        vsync: this,
        value: value,
      )..addListener(_onAlphaTick);
      _target = target;
      _placed = target;
    } else if (target != _target) {
      _target = target;
      if (MediaQuery.disableAnimationsOf(context)) {
        _width.value = value;
        _alpha.value = value;
      } else {
        _animateSpring(_width, value, _fastSpatialSpring);
        _animateSpring(_alpha, value, _fastEffectsSpring);
      }
    }
    _scope = scope;
    scope?.placed.value = _placed;
  }

  @override
  void dispose() {
    _widthController?.dispose();
    _alphaController?.dispose();
    super.dispose();
  }

  void _onAlphaTick() {
    final placed = _alpha.value != 0;
    if (placed == _placed) return;
    _scope?.placed.value = placed;
    setState(() => _placed = placed);
  }

  /// The icon and the label. The label wraps in the width the item is
  /// given, and at most in the screen's width when that is unbounded (the
  /// menu placed without a width), so the item never runs off screen. No
  /// LayoutBuilder, so the item has intrinsic sizes and a dry layout.
  Widget _itemContent(BuildContext context) {
    final screenWidth = MediaQuery.maybeSizeOf(context)?.width;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: _fabMenuItemContentSpacingHorizontal,
      children: [
        widget.icon,
        if (screenWidth != null) Flexible(child: widget.text) else widget.text,
      ],
    );
    if (screenWidth == null) return row;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.max(
          0.0,
          screenWidth -
              2 * _fabMenuPaddingHorizontal -
              _fabMenuItemContentPaddingStart -
              _fabMenuItemContentPaddingEnd,
        ),
      ),
      child: row,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final containerColor =
        widget.containerColor ?? theme.colorScheme.primaryContainer;
    final contentColor =
        widget.contentColor ?? _contentColorFor(context, containerColor);
    final textDirection = Directionality.of(context);
    const shape = StadiumBorder();

    return ExcludeFocus(
      excluding: !_placed,
      child: ExcludeSemantics(
        excluding: !_placed,
        child: IgnorePointer(
          ignoring: !_placed,
          child: FadeTransition(
            opacity: _alpha,
            // Upstream's Surface(onClick) sets no role, so neither does
            // this: the ink well's tap action is what TalkBack offers.
            child: Semantics(
              container: true,
              child: Material(
                color: containerColor,
                shape: shape,
                clipBehavior: Clip.antiAlias,
                animationDuration: Duration.zero,
                textStyle: (theme.textTheme.titleMedium ?? const TextStyle())
                    .copyWith(color: contentColor),
                child: InkWell(
                  onTap: widget.onPressed,
                  customBorder: shape,
                  splashFactory: InkRipple.splashFactory,
                  splashColor: contentColor.withValues(
                    alpha: _pressedStateLayerOpacity,
                  ),
                  highlightColor: Colors.transparent,
                  focusColor: contentColor.withValues(
                    alpha: _focusStateLayerOpacity,
                  ),
                  hoverColor: contentColor.withValues(
                    alpha: _hoverStateLayerOpacity,
                  ),
                  child: _FabMenuItemWidth(
                    progress: _width,
                    horizontalAlignment:
                        _scope?.horizontalAlignment ?? CrossAxisAlignment.end,
                    textDirection: textDirection,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: _fabMenuItemMinWidth,
                        minHeight: _fabMenuItemHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: _fabMenuItemContentPaddingStart,
                          end: _fabMenuItemContentPaddingEnd,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: contentColor,
                            size: _fabMenuItemIconSize,
                          ),
                          child: _itemContent(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lays its child out at full width and takes [progress] of that width,
/// keeping the child aligned to [horizontalAlignment]: the item's width
/// animation. The item's shape clips what lies outside.
class _FabMenuItemWidth extends SingleChildRenderObjectWidget {
  const _FabMenuItemWidth({
    required this.progress,
    required this.horizontalAlignment,
    required this.textDirection,
    super.child,
  });

  final Animation<double> progress;
  final CrossAxisAlignment horizontalAlignment;
  final TextDirection textDirection;

  @override
  _RenderFabMenuItemWidth createRenderObject(BuildContext context) =>
      _RenderFabMenuItemWidth(
        progress: progress,
        horizontalAlignment: horizontalAlignment,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFabMenuItemWidth renderObject,
  ) {
    renderObject
      ..progress = progress
      ..horizontalAlignment = horizontalAlignment
      ..textDirection = textDirection;
  }
}

class _RenderFabMenuItemWidth extends RenderShiftedBox {
  _RenderFabMenuItemWidth({
    required this._progress,
    required this._horizontalAlignment,
    required this._textDirection,
  }) : super(null);

  Animation<double> get progress => _progress;
  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) _progress.removeListener(markNeedsLayout);
    _progress = value;
    if (attached) _progress.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  CrossAxisAlignment get horizontalAlignment => _horizontalAlignment;
  CrossAxisAlignment _horizontalAlignment;
  set horizontalAlignment(CrossAxisAlignment value) {
    if (value == _horizontalAlignment) return;
    _horizontalAlignment = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsLayout);
    super.detach();
  }

  // The spatial spring overshoots, so the width can briefly exceed the
  // content's; it never goes below zero.
  double get _widthFactor => math.max(progress.value, 0.0);

  @override
  double computeMinIntrinsicWidth(double height) =>
      super.computeMinIntrinsicWidth(height) * _widthFactor;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      super.computeMaxIntrinsicWidth(height) * _widthFactor;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints);
    return constraints.constrain(
      Size(childSize.width * _widthFactor, childSize.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    final width = child.size.width * _widthFactor;
    size = constraints.constrain(Size(width, child.size.height));
    (child.parentData! as BoxParentData).offset = Offset(
      _alignHorizontally(
        horizontalAlignment,
        child.size.width,
        size.width,
        textDirection,
      ),
      0,
    );
  }
}

/// Compose's `contentColorFor`: the theme's "on" color for [background], or
/// the ambient content color when [background] is not a theme color. The
/// icon theme's color stands in for Compose's `LocalContentColor`; the
/// deprecated `background` and `surfaceVariant` roles are left out.
Color _contentColorFor(BuildContext context, Color background) {
  final cs = Theme.of(context).colorScheme;
  final pairs = <(Color, Color)>[
    (cs.primary, cs.onPrimary),
    (cs.secondary, cs.onSecondary),
    (cs.tertiary, cs.onTertiary),
    (cs.error, cs.onError),
    (cs.primaryContainer, cs.onPrimaryContainer),
    (cs.secondaryContainer, cs.onSecondaryContainer),
    (cs.tertiaryContainer, cs.onTertiaryContainer),
    (cs.errorContainer, cs.onErrorContainer),
    (cs.inverseSurface, cs.onInverseSurface),
    (cs.surface, cs.onSurface),
    (cs.surfaceBright, cs.onSurface),
    (cs.surfaceContainer, cs.onSurface),
    (cs.surfaceContainerHigh, cs.onSurface),
    (cs.surfaceContainerHighest, cs.onSurface),
    (cs.surfaceContainerLow, cs.onSurface),
    (cs.surfaceContainerLowest, cs.onSurface),
    (cs.surfaceDim, cs.onSurface),
    (cs.primaryFixed, cs.onPrimaryFixed),
    (cs.primaryFixedDim, cs.onPrimaryFixed),
    (cs.secondaryFixed, cs.onSecondaryFixed),
    (cs.secondaryFixedDim, cs.onSecondaryFixed),
    (cs.tertiaryFixed, cs.onTertiaryFixed),
    (cs.tertiaryFixedDim, cs.onTertiaryFixed),
  ];
  for (final (container, content) in pairs) {
    if (container == background) return content;
  }
  return IconTheme.of(context).color ?? cs.onSurface;
}

// ---------------------------------------------------------------------------
// ToggleFloatingActionButton
// ---------------------------------------------------------------------------

/// A FAB that animates its container size, corner radius and color as it is
/// toggled, for use as the [M3EFabMenu.button].
///
/// Port of Compose's `ToggleFloatingActionButton`. A checked progress
/// springs between 0 and 1 on the expressive fast-spatial spring when
/// [checked] changes, and drives [containerColor], [containerSize] and
/// [containerCornerRadius] (by default the primaryContainer 56dp FAB with
/// 16dp corners turning into the primary 56dp round close button). The
/// widget keeps the size of the unchecked container and aligns the
/// container in it by [contentAlignment].
///
/// [builder] builds the content from the checked progress, typically an
/// [Icon] that switches from add to close at 0.5, wrapped in
/// [M3EToggleFabDefaults.animateIcon].
class M3EToggleFab extends StatefulWidget {
  const M3EToggleFab({
    super.key,
    required this.checked,
    required this.onCheckedChange,
    this.containerColor,
    this.contentAlignment = AlignmentDirectional.topEnd,
    this.containerSize,
    this.containerCornerRadius,
    this.semanticLabel,
    required this.builder,
  });

  /// Whether the button is checked (its menu is open).
  final bool checked;

  /// Called with the requested new [checked] value when the button is tapped.
  final ValueChanged<bool> onCheckedChange;

  /// The container color for a checked progress. Defaults to
  /// [M3EToggleFabDefaults.containerColor].
  final Color Function(double progress)? containerColor;

  /// Where the container sits as it shrinks.
  final AlignmentGeometry contentAlignment;

  /// The container size for a checked progress. Defaults to
  /// [M3EToggleFabDefaults.containerSize].
  final double Function(double progress)? containerSize;

  /// The container corner radius for a checked progress. Defaults to
  /// [M3EToggleFabDefaults.containerCornerRadius].
  final double Function(double progress)? containerCornerRadius;

  /// The button's accessibility label.
  final String? semanticLabel;

  /// Builds the content for the current checked progress.
  final Widget Function(BuildContext context, double checkedProgress) builder;

  @override
  State<M3EToggleFab> createState() => _M3EToggleFabState();
}

class _M3EToggleFabState extends State<M3EToggleFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _checkedProgress;

  @override
  void initState() {
    super.initState();
    _checkedProgress = AnimationController.unbounded(
      vsync: this,
      value: widget.checked ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant M3EToggleFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checked == widget.checked) return;
    final target = widget.checked ? 1.0 : 0.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _checkedProgress.value = target;
    } else {
      _animateSpring(_checkedProgress, target, _fastSpatialSpring);
    }
  }

  @override
  void dispose() {
    _checkedProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final containerColor =
        widget.containerColor ?? M3EToggleFabDefaults.containerColor(context);
    final containerSize =
        widget.containerSize ?? M3EToggleFabDefaults.containerSize();
    final containerCornerRadius =
        widget.containerCornerRadius ??
        M3EToggleFabDefaults.containerCornerRadius();
    final initialSize = containerSize(0);
    // hypot(initialSize / 2, initialSize / 2), as upstream.
    final rippleRadius = math.sqrt2 * initialSize / 2;
    // Upstream's ripple takes the ambient LocalContentColor; the icon
    // theme's color is the Flutter counterpart.
    final rippleColor =
        IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;

    return SizedBox.square(
      dimension: initialSize,
      child: AnimatedBuilder(
        animation: _checkedProgress,
        builder: (context, _) {
          final progress = _checkedProgress.value;
          final size = containerSize(progress);
          final shape = RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              containerCornerRadius(progress),
            ),
          );
          // Upstream lays the container out at its own size, which the
          // spring overshoots past the initial size when closing; Compose
          // centres a child bigger than its constraints on the space it
          // gets, so the container grows past the box around it.
          return Align(
            alignment: widget.contentAlignment,
            child: SizedBox.square(
              dimension: math.min(size, initialSize),
              child: OverflowBox(
                minWidth: size,
                maxWidth: size,
                minHeight: size,
                maxHeight: size,
                // Upstream's toggleable sets no role; Flutter has no checked
                // state without one, so TalkBack calls it a checkbox.
                child: Semantics(
                  container: true,
                  checked: widget.checked,
                  label: widget.semanticLabel,
                  child: Material(
                    color: containerColor(progress),
                    shadowColor: const Color(0xFF000000),
                    elevation: _fabShadowElevation,
                    shape: shape,
                    clipBehavior: Clip.antiAlias,
                    animationDuration: Duration.zero,
                    child: InkWell(
                      onTap: () => widget.onCheckedChange(!widget.checked),
                      customBorder: shape,
                      radius: rippleRadius,
                      splashFactory: InkRipple.splashFactory,
                      splashColor: rippleColor.withValues(
                        alpha: _pressedStateLayerOpacity,
                      ),
                      highlightColor: Colors.transparent,
                      focusColor: rippleColor.withValues(
                        alpha: _focusStateLayerOpacity,
                      ),
                      hoverColor: rippleColor.withValues(
                        alpha: _hoverStateLayerOpacity,
                      ),
                      child: Center(child: widget.builder(context, progress)),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The default values used by [M3EToggleFab]: Compose's
/// `ToggleFloatingActionButtonDefaults`.
///
/// Each returns a function of the checked progress (0 to 1, overshooting
/// with the spring) that interpolates from its initial to its final value.
abstract final class M3EToggleFabDefaults {
  /// From [initialColor] (primaryContainer) to [finalColor] (primary).
  static Color Function(double progress) containerColor(
    BuildContext context, {
    Color? initialColor,
    Color? finalColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    final start = initialColor ?? cs.primaryContainer;
    final stop = finalColor ?? cs.primary;
    return (progress) => _lerpColor(start, stop, progress);
  }

  /// From [initialSize] (56dp) to [finalSize] (56dp).
  static double Function(double progress) containerSize([
    double initialSize = _fabInitialSize,
    double finalSize = _fabFinalSize,
  ]) =>
      (progress) => _lerpDouble(initialSize, finalSize, progress);

  /// From the medium FAB's 80dp to 56dp.
  static double Function(double progress) containerSizeMedium() =>
      containerSize(_fabMediumInitialSize);

  /// From the large FAB's 96dp to 56dp.
  static double Function(double progress) containerSizeLarge() =>
      containerSize(_fabLargeInitialSize);

  /// From [initialRadius] (16dp) to [finalRadius] (28dp, round at 56dp).
  static double Function(double progress) containerCornerRadius([
    double initialRadius = _fabInitialCornerRadius,
    double finalRadius = _fabFinalCornerRadius,
  ]) =>
      (progress) => _lerpDouble(initialRadius, finalRadius, progress);

  /// From the medium FAB's 20dp to 28dp.
  static double Function(double progress) containerCornerRadiusMedium() =>
      containerCornerRadius(_fabMediumInitialCornerRadius);

  /// From the large FAB's 28dp to 28dp.
  static double Function(double progress) containerCornerRadiusLarge() =>
      containerCornerRadius(_fabLargeInitialCornerRadius);

  /// From [initialColor] (onPrimaryContainer) to [finalColor] (onPrimary).
  static Color Function(double progress) iconColor(
    BuildContext context, {
    Color? initialColor,
    Color? finalColor,
  }) {
    final cs = Theme.of(context).colorScheme;
    final start = initialColor ?? cs.onPrimaryContainer;
    final stop = finalColor ?? cs.onPrimary;
    return (progress) => _lerpColor(start, stop, progress);
  }

  /// From [initialSize] (24dp) to [finalSize] (20dp).
  static double Function(double progress) iconSize([
    double initialSize = _fabInitialIconSize,
    double finalSize = _fabFinalIconSize,
  ]) =>
      (progress) => _lerpDouble(initialSize, finalSize, progress);

  /// From the medium FAB's 28dp to 20dp.
  static double Function(double progress) iconSizeMedium() =>
      iconSize(_fabMediumInitialIconSize);

  /// From the large FAB's 36dp to 20dp.
  static double Function(double progress) iconSizeLarge() =>
      iconSize(_fabLargeInitialIconSize);

  /// Compose's `Modifier.animateIcon`: sizes [child] to [size] and tints it
  /// with [color] for [checkedProgress] (by default [iconSize] and
  /// [iconColor]).
  static Widget animateIcon({
    required double checkedProgress,
    Color Function(double progress)? color,
    double Function(double progress)? size,
    required Widget child,
  }) => _AnimatedToggleFabIcon(
    checkedProgress: checkedProgress,
    color: color,
    size: size,
    child: child,
  );
}

class _AnimatedToggleFabIcon extends StatelessWidget {
  const _AnimatedToggleFabIcon({
    required this.checkedProgress,
    required this.color,
    required this.size,
    required this.child,
  });

  final double checkedProgress;
  final Color Function(double progress)? color;
  final double Function(double progress)? size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dimension = (size ?? M3EToggleFabDefaults.iconSize())(
      checkedProgress,
    );
    final tint = (color ?? M3EToggleFabDefaults.iconColor(context))(
      checkedProgress,
    );
    return SizedBox.square(
      dimension: dimension,
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        child: IconTheme.merge(
          data: IconThemeData(color: tint, size: dimension),
          child: child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Color lerp (androidx.compose.ui.graphics)
// ---------------------------------------------------------------------------

/// Compose's `lerp(Color, Color, Float)`: interpolates in Oklab, with the
/// fraction clamped to 0..1.
Color _lerpColor(Color start, Color stop, double fraction) {
  final t = clampDouble(fraction, 0, 1);
  final from = _toOklab(start);
  final to = _toOklab(stop);
  double mix(double a, double b) => a + (b - a) * t;
  return _fromOklab(
    mix(from.l, to.l),
    mix(from.a, to.a),
    mix(from.b, to.b),
    mix(start.a, stop.a),
  );
}

({double l, double a, double b}) _toOklab(Color color) {
  final r = _srgbToLinear(color.r);
  final g = _srgbToLinear(color.g);
  final b = _srgbToLinear(color.b);
  final l = _cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = _cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = _cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

Color _fromOklab(double lightness, double a, double b, double alpha) {
  // Oklab.toXyz clamps the components to the color space's range.
  final ll = clampDouble(lightness, 0, 1);
  final aa = clampDouble(a, -0.5, 0.5);
  final bb = clampDouble(b, -0.5, 0.5);
  final l1 = ll + 0.3963377774 * aa + 0.2158037573 * bb;
  final m1 = ll - 0.1055613458 * aa - 0.0638541728 * bb;
  final s1 = ll - 0.0894841775 * aa - 1.2914855480 * bb;
  final l = l1 * l1 * l1;
  final m = m1 * m1 * m1;
  final s = s1 * s1 * s1;
  // Converting back to sRGB packs the channels into 8 bits, as Compose's
  // sRGB colors are.
  int channel(double value) => (value * 255 + 0.5).floor();
  return Color.fromARGB(
    channel(clampDouble(alpha, 0, 1)),
    channel(
      _linearToSrgb(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    ),
    channel(
      _linearToSrgb(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    ),
    channel(
      _linearToSrgb(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s),
    ),
  );
}

double _srgbToLinear(double c) =>
    c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

double _linearToSrgb(double c) => clampDouble(
  c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055,
  0,
  1,
);

double _cbrt(double x) =>
    x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
