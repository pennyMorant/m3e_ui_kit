/*
 * Copyright 2025 The Android Open Source Project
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
 * Modified for m3e_ui_kit: a Dart port of AppBarRow.kt, AppBarColumn.kt and
 * AppBarDsl.kt from androidx.compose.material3 1.5.0 (AppBarRow,
 * AppBarColumn, the clickableItem, toggleableItem and customItem of
 * AppBarScope, AppBarMenuState, OverflowMeasurePolicy and
 * AppBarOverflowIndicator). The DSL becomes a list of item objects, the
 * DropdownMenu Flutter's MenuAnchor, and the indicator's label is Compose's
 * "More options" string resource, in English and Chinese.
 */

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_compose_strings.dart';
import '../platform/m3e_overflow_menu.dart';

/// Builds what an [M3EAppBarItem.custom] item shows in the overflow menu,
/// given the menu's [M3EAppBarMenuState]; or an overflow indicator.
typedef M3EAppBarMenuStateWidgetBuilder = Widget Function(
  BuildContext context,
  M3EAppBarMenuState menuState,
);

/// Whether the overflow menu of an [M3EAppBarRow] or [M3EAppBarColumn] is
/// showing. Mirrors Compose's `AppBarMenuState`; the row or column makes
/// one and passes it to its overflow indicator and its custom items.
class M3EAppBarMenuState extends ChangeNotifier {
  /// Creates a menu state, with the menu not showing.
  M3EAppBarMenuState();

  /// Whether the overflow menu is showing.
  bool get isShowing => _isShowing;
  bool _isShowing = false;

  /// Shows the overflow menu.
  void show() {
    if (_isShowing) return;
    _isShowing = true;
    notifyListeners();
  }

  /// Closes the overflow menu.
  void dismiss() {
    if (!_isShowing) return;
    _isShowing = false;
    notifyListeners();
  }
}

enum _AppBarItemKind { clickable, toggleable, custom }

/// An item of an [M3EAppBarRow] or [M3EAppBarColumn]: how it shows in the
/// bar, and in the overflow menu when it does not fit. Mirrors the items
/// Compose's `AppBarScope` DSL adds (`clickableItem`, `toggleableItem` and
/// `customItem`), as a list of items in place of the DSL.
@immutable
class M3EAppBarItem {
  /// An icon button that calls [onPressed], with [label] as its tooltip; in
  /// the menu, a menu item with [label] as its text. Compose's
  /// `clickableItem`.
  const M3EAppBarItem.clickable({
    required VoidCallback this.onPressed,
    required Widget this.icon,
    required String this.label,
    this.enabled = true,
  }) : _kind = _AppBarItemKind.clickable,
       selected = false,
       onChanged = null,
       appBarContent = null,
       menuContent = null;

  /// An icon toggle button, primary when [selected], that calls [onChanged]
  /// with the opposite of [selected], with [label] as its tooltip; in the
  /// menu, a menu item with [label] as its text that does the same.
  /// Compose's `toggleableItem` (its `checked` and `onCheckedChange`).
  const M3EAppBarItem.toggleable({
    required this.selected,
    required ValueChanged<bool> this.onChanged,
    required Widget this.icon,
    required String this.label,
    this.enabled = true,
  }) : _kind = _AppBarItemKind.toggleable,
       onPressed = null,
       appBarContent = null,
       menuContent = null;

  /// Any widget in the bar, and what [menuContent] builds in the menu,
  /// typically a [MenuItemButton]. Compose's `customItem`.
  const M3EAppBarItem.custom({
    required Widget this.appBarContent,
    required M3EAppBarMenuStateWidgetBuilder this.menuContent,
  }) : _kind = _AppBarItemKind.custom,
       onPressed = null,
       selected = false,
       onChanged = null,
       icon = null,
       label = null,
       enabled = true;

  final _AppBarItemKind _kind;

  /// A clickable item's action.
  final VoidCallback? onPressed;

  /// Whether a toggleable item is on.
  final bool selected;

  /// A toggleable item's action, given the value it changes to.
  final ValueChanged<bool>? onChanged;

  /// The icon of a clickable or toggleable item, typically an [Icon].
  final Widget? icon;

  /// The tooltip of a clickable or toggleable item in the bar, and its text
  /// in the menu.
  final String? label;

  /// Whether a clickable or toggleable item responds to input.
  final bool enabled;

  /// What a custom item shows in the bar.
  final Widget? appBarContent;

  /// What a custom item shows in the overflow menu.
  final M3EAppBarMenuStateWidgetBuilder? menuContent;

  /// Compose's `AppbarContent()`: an icon button (in a tooltip box) or the
  /// custom content.
  Widget _buildBarContent(BuildContext context) {
    switch (_kind) {
      case _AppBarItemKind.clickable:
        return IconButton(
          onPressed: enabled ? onPressed : null,
          tooltip: label,
          icon: icon!,
        );
      case _AppBarItemKind.toggleable:
        final primary = Theme.of(context).colorScheme.primary;
        // Compose's IconToggleButton is a checkbox to assistive tech, its
        // icon primary when checked (iconToggleButtonColors()).
        return MergeSemantics(
          child: Semantics(
            checked: selected,
            child: IconButton(
              onPressed: enabled ? () => onChanged!(!selected) : null,
              tooltip: label,
              style: selected
                  ? ButtonStyle(
                      foregroundColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.disabled)
                            ? null
                            : primary,
                      ),
                    )
                  : null,
              icon: icon!,
            ),
          ),
        );
      case _AppBarItemKind.custom:
        return appBarContent!;
    }
  }

  /// Compose's `MenuContent(state)`: a menu item that acts and closes the
  /// menu, or the custom menu content.
  Widget _buildMenuContent(BuildContext context, M3EAppBarMenuState menuState) {
    switch (_kind) {
      case _AppBarItemKind.clickable:
        return MenuItemButton(
          style: m3eMenuItemStyle,
          onPressed: enabled
              ? () {
                  onPressed!();
                  menuState.dismiss();
                }
              : null,
          child: Text(label!),
        );
      case _AppBarItemKind.toggleable:
        return MenuItemButton(
          style: m3eMenuItemStyle,
          onPressed: enabled
              ? () {
                  onChanged!(!selected);
                  menuState.dismiss();
                }
              : null,
          child: Text(label!),
        );
      case _AppBarItemKind.custom:
        return menuContent!(context, menuState);
    }
  }
}

/// Material 3 Expressive app bar row: [items] side by side, and an overflow
/// indicator in place of those that do not fit, which opens a menu of them.
///
/// Port of Compose's `AppBarRow`. The items are laid out from the start, in
/// reading direction, as long as they fit; the indicator's width is kept for
/// it, except that the last item may take it. Those that do not fit, and
/// all from the [maxItemCount]th on when there are more, show in a menu
/// below the indicator instead, which [overflowIndicator] builds (by
/// default an [M3EAppBarOverflowIndicator]).
///
/// Use it among a top app bar's actions, or in a toolbar, where it gets a
/// bounded width: in a [Row], wrap it in a [Flexible].
class M3EAppBarRow extends StatelessWidget {
  /// Creates a row of [items].
  const M3EAppBarRow({
    super.key,
    required this.items,
    this.overflowIndicator,
    this.maxItemCount,
  }) : assert(maxItemCount == null || maxItemCount > 0);

  /// The items, from the start.
  final List<M3EAppBarItem> items;

  /// Builds the overflow indicator, which shows or dismisses the menu
  /// through the [M3EAppBarMenuState] it is given. Defaults to an
  /// [M3EAppBarOverflowIndicator].
  final M3EAppBarMenuStateWidgetBuilder? overflowIndicator;

  /// The most items the row shows, the overflow indicator included: with
  /// more items, at most `maxItemCount - 1` show, and the rest go into the
  /// menu. No limit when null.
  final int? maxItemCount;

  @override
  Widget build(BuildContext context) => _AppBarOverflow(
    items: items,
    overflowIndicator: overflowIndicator,
    maxItemCount: maxItemCount,
    vertical: false,
  );
}

/// Material 3 Expressive app bar column: [items] one under the other, and
/// an overflow indicator in place of those that do not fit, which opens a
/// menu of them.
///
/// Port of Compose's `AppBarColumn`; it lays out its items from the top as
/// [M3EAppBarRow] does from the start, and starts them at its start edge.
/// Use it where it gets a bounded height: in a [Column], wrap it in a
/// [Flexible].
class M3EAppBarColumn extends StatelessWidget {
  /// Creates a column of [items].
  const M3EAppBarColumn({
    super.key,
    required this.items,
    this.overflowIndicator,
    this.maxItemCount,
  }) : assert(maxItemCount == null || maxItemCount > 0);

  /// The items, from the top.
  final List<M3EAppBarItem> items;

  /// Builds the overflow indicator, which shows or dismisses the menu
  /// through the [M3EAppBarMenuState] it is given. Defaults to an
  /// [M3EAppBarOverflowIndicator].
  final M3EAppBarMenuStateWidgetBuilder? overflowIndicator;

  /// The most items the column shows, the overflow indicator included: with
  /// more items, at most `maxItemCount - 1` show, and the rest go into the
  /// menu. No limit when null.
  final int? maxItemCount;

  @override
  Widget build(BuildContext context) => _AppBarOverflow(
    items: items,
    overflowIndicator: overflowIndicator,
    maxItemCount: maxItemCount,
    vertical: true,
  );
}

/// The default overflow indicator of an [M3EAppBarRow] or
/// [M3EAppBarColumn]: a standard icon button with a vertical ellipsis,
/// named "More options", that shows the menu of [menuState], or dismisses
/// it when it is showing. Port of Compose's `AppBarOverflowIndicator`.
class M3EAppBarOverflowIndicator extends StatelessWidget {
  /// Creates an overflow indicator for [menuState].
  const M3EAppBarOverflowIndicator({
    super.key,
    required this.menuState,
    this.enabled = true,
    this.style,
    this.semanticLabel,
  });

  /// The menu the indicator shows and dismisses.
  final M3EAppBarMenuState menuState;

  /// Whether the indicator responds to input.
  final bool enabled;

  /// The icon button's style, in place of Compose's `shape` and `colors`.
  final ButtonStyle? style;

  /// The indicator's name and tooltip. Defaults to "More options", in the
  /// app's language when it is Chinese.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: enabled
          ? () {
              if (menuState.isShowing) {
                menuState.dismiss();
              } else {
                menuState.show();
              }
            }
          : null,
      tooltip:
          semanticLabel ?? ComposeString.floatingToolbarMoreOptions.of(context),
      style: style,
      icon: const Icon(Icons.more_vert),
    );
  }
}

/// The row's or column's items, its overflow indicator and its menu:
/// Compose's two-content `Layout` with an `OverflowMeasurePolicy`.
class _AppBarOverflow extends StatefulWidget {
  const _AppBarOverflow({
    required this.items,
    required this.overflowIndicator,
    required this.maxItemCount,
    required this.vertical,
  });

  final List<M3EAppBarItem> items;
  final M3EAppBarMenuStateWidgetBuilder? overflowIndicator;
  final int? maxItemCount;
  final bool vertical;

  @override
  State<_AppBarOverflow> createState() => _AppBarOverflowState();
}

class _AppBarOverflowState extends State<_AppBarOverflow> {
  final M3EAppBarMenuState _menuState = M3EAppBarMenuState();
  final MenuController _menuController = MenuController();

  /// Compose's `AppBarOverflowState.visibleItemCount`, as the last layout
  /// found it: the items after it are in the menu.
  late int _visibleItemCount = widget.items.length;
  int? _reportedVisibleItemCount;

  @override
  void initState() {
    super.initState();
    _menuState.addListener(_syncMenu);
  }

  @override
  void dispose() {
    _menuState
      ..removeListener(_syncMenu)
      ..dispose();
    super.dispose();
  }

  void _syncMenu() {
    if (_menuState.isShowing) {
      if (!_menuController.isOpen) _menuController.open();
    } else if (_menuController.isOpen) {
      _menuController.close();
    }
  }

  /// Takes the visible item count the layout found, in the next frame.
  void _handleVisibleItemCount(int count) {
    _reportedVisibleItemCount = count;
    if (count == _visibleItemCount) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final reported = _reportedVisibleItemCount;
      if (!mounted || reported == null || reported == _visibleItemCount) {
        return;
      }
      setState(() => _visibleItemCount = reported);
      if (reported >= widget.items.length) _menuState.dismiss();
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final visible = math.min(_visibleItemCount, items.length);
    final overflowing = visible < items.length;
    final indicator = widget.overflowIndicator;
    return _OverflowLayout(
      vertical: widget.vertical,
      maxItemCount: widget.maxItemCount,
      textDirection: Directionality.of(context),
      onVisibleItemCountChanged: _handleVisibleItemCount,
      children: [
        for (var i = 0; i < items.length; i++)
          // An item that is not placed takes no focus, as in Compose.
          ExcludeFocus(
            excluding: i >= visible,
            child: Builder(builder: items[i]._buildBarContent),
          ),
        ExcludeFocus(
          excluding: !overflowing,
          child: M3EMenuBackScope(
            menuState: _menuState,
            isShowing: () => _menuState.isShowing,
            dismiss: _menuState.dismiss,
            child: MenuAnchor(
              controller: _menuController,
              onOpen: _menuState.show,
              onClose: _menuState.dismiss,
              menuChildren: [
                for (final item in items.skip(visible))
                  Builder(
                    builder: (context) =>
                        item._buildMenuContent(context, _menuState),
                  ),
              ],
              builder: (context, controller, child) => indicator == null
                  ? M3EAppBarOverflowIndicator(menuState: _menuState)
                  : indicator(context, _menuState),
            ),
          ),
        ),
      ],
    );
  }
}

class _OverflowLayout extends MultiChildRenderObjectWidget {
  const _OverflowLayout({
    required this.vertical,
    required this.maxItemCount,
    required this.textDirection,
    required this.onVisibleItemCountChanged,
    required super.children,
  });

  final bool vertical;
  final int? maxItemCount;
  final TextDirection textDirection;
  final ValueChanged<int> onVisibleItemCountChanged;

  @override
  _RenderOverflowLayout createRenderObject(BuildContext context) =>
      _RenderOverflowLayout(
        vertical: vertical,
        maxItemCount: maxItemCount,
        textDirection: textDirection,
        onVisibleItemCountChanged: onVisibleItemCountChanged,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOverflowLayout renderObject,
  ) {
    renderObject
      ..vertical = vertical
      ..maxItemCount = maxItemCount
      ..textDirection = textDirection
      ..onVisibleItemCountChanged = onVisibleItemCountChanged;
  }
}

class _OverflowParentData extends ContainerBoxParentData<RenderBox> {}

/// What the overflow measure finds: how many items show, whether the
/// indicator does, and the layout's size.
typedef _OverflowMeasure = ({int visible, bool overflowing, Size size});

/// Compose's `OverflowMeasurePolicy`: the items, then the overflow
/// indicator as the last child.
class _RenderOverflowLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OverflowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OverflowParentData> {
  _RenderOverflowLayout({
    required this._vertical,
    required this._maxItemCount,
    required this._textDirection,
    required this.onVisibleItemCountChanged,
  });

  bool get vertical => _vertical;
  bool _vertical;
  set vertical(bool value) {
    if (_vertical == value) return;
    _vertical = value;
    markNeedsLayout();
  }

  int? get maxItemCount => _maxItemCount;
  int? _maxItemCount;
  set maxItemCount(int? value) {
    if (_maxItemCount == value) return;
    _maxItemCount = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  ValueChanged<int> onVisibleItemCountChanged;

  int _visibleItemCount = -1;
  bool _overflowing = false;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OverflowParentData) {
      child.parentData = _OverflowParentData();
    }
  }

  double _main(Size size) => _vertical ? size.height : size.width;
  double _cross(Size size) => _vertical ? size.width : size.height;

  /// `subtractConstraintSafely`: an unbounded space stays unbounded.
  static double _subtract(double space, double size) =>
      space == double.infinity ? space : math.max(0, space - size);

  _OverflowMeasure _measure(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final overflow = lastChild;
    if (overflow == null) {
      return (visible: 0, overflowing: false, size: constraints.smallest);
    }
    final loose = constraints.loosen();
    // First, keep room for the overflow indicator: its max intrinsic size.
    final reserved = _vertical
        ? overflow.getMaxIntrinsicHeight(constraints.maxWidth)
        : overflow.getMaxIntrinsicWidth(constraints.maxHeight);
    var remaining = _subtract(
      _vertical ? constraints.maxHeight : constraints.maxWidth,
      reserved,
    );
    final itemCount = childCount - 1;
    var current = 0.0;
    var crossSize = 0.0;
    var visible = 0;
    // Then take items while they fit; the last item may take the
    // indicator's room.
    var index = 0;
    for (
      var child = firstChild;
      child != null && child != overflow;
      child = childAfter(child), index++
    ) {
      final size = layoutChild(child, loose);
      if (visible != index) continue;
      final isLast = index == itemCount - 1;
      if (!isLast && _maxItemCount != null && index == _maxItemCount! - 1) {
        continue;
      }
      final space = _main(size);
      final fits =
          space <= remaining || (isLast && space <= remaining + reserved);
      if (!fits) continue;
      visible++;
      current += space;
      crossSize = math.max(crossSize, _cross(size));
      remaining = _subtract(remaining, space);
    }
    final overflowing = visible != itemCount;
    if (!overflowing) {
      // Laid out, though not placed.
      layoutChild(overflow, loose);
    } else {
      final limit = remaining + reserved;
      final size = layoutChild(
        overflow,
        _vertical
            ? loose.copyWith(maxHeight: math.min(loose.maxHeight, limit))
            : loose.copyWith(maxWidth: math.min(loose.maxWidth, limit)),
      );
      current += _main(size);
      crossSize = math.max(crossSize, _cross(size));
    }
    return (
      visible: visible,
      overflowing: overflowing,
      size: constraints.constrain(
        _vertical ? Size(crossSize, current) : Size(current, crossSize),
      ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final measure = _measure(constraints, ChildLayoutHelper.layoutChild);
    size = measure.size;
    _overflowing = measure.overflowing;
    final ltr = _textDirection == TextDirection.ltr;
    var position = 0.0;
    void place(RenderBox child) {
      final childSize = child.size;
      (child.parentData! as _OverflowParentData).offset = _vertical
          ? Offset(ltr ? 0 : size.width - childSize.width, position)
          : Offset(ltr ? position : size.width - position - childSize.width, 0);
      position += _main(childSize);
    }

    var child = firstChild;
    for (var i = 0; i < measure.visible && child != null; i++) {
      place(child);
      child = childAfter(child);
    }
    if (_overflowing) place(lastChild!);
    if (measure.visible != _visibleItemCount) {
      _visibleItemCount = measure.visible;
      onVisibleItemCountChanged(measure.visible);
    }
  }

  /// The children that are placed: the visible items, then the indicator
  /// when there is overflow.
  Iterable<RenderBox> get _placed sync* {
    var child = firstChild;
    for (var i = 0; i < _visibleItemCount && child != null; i++) {
      if (child == lastChild) return;
      yield child;
      child = childAfter(child);
    }
    if (_overflowing && lastChild != null) yield lastChild!;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _placed) {
      context.paintChild(
        child,
        offset + (child.parentData! as _OverflowParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _placed.toList().reversed) {
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as _OverflowParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    _placed.forEach(visitor);
  }

  Iterable<RenderBox> get _items sync* {
    for (
      var child = firstChild;
      child != null && child != lastChild;
      child = childAfter(child)
    ) {
      yield child;
    }
  }

  double _mainIntrinsic(double cross, bool max) {
    var sum = 0.0;
    for (final child in _items) {
      sum += _vertical
          ? (max
                ? child.getMaxIntrinsicHeight(cross)
                : child.getMinIntrinsicHeight(cross))
          : (max
                ? child.getMaxIntrinsicWidth(cross)
                : child.getMinIntrinsicWidth(cross));
    }
    if (max) return sum;
    // At the least, the indicator alone.
    final overflow = lastChild;
    if (overflow == null || _items.isEmpty) return sum;
    final indicator = _vertical
        ? overflow.getMinIntrinsicHeight(cross)
        : overflow.getMinIntrinsicWidth(cross);
    return math.min(sum, indicator);
  }

  double _crossIntrinsic(bool max) {
    var result = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      result = math.max(
        result,
        _vertical
            ? (max
                  ? child.getMaxIntrinsicWidth(double.infinity)
                  : child.getMinIntrinsicWidth(double.infinity))
            : (max
                  ? child.getMaxIntrinsicHeight(double.infinity)
                  : child.getMinIntrinsicHeight(double.infinity)),
      );
    }
    return result;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _vertical ? _crossIntrinsic(false) : _mainIntrinsic(height, false);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _vertical ? _crossIntrinsic(true) : _mainIntrinsic(height, true);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _vertical ? _mainIntrinsic(width, false) : _crossIntrinsic(false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _vertical ? _mainIntrinsic(width, true) : _crossIntrinsic(true);
}
