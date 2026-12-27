// Copyright 2020 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0:
// TabRow.kt, Tab.kt, PrimaryNavigationTabTokens.kt and
// SecondaryNavigationTabTokens.kt.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_state_layer.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';

/// `PrimaryNavigationTabTokens.ContainerHeight`, a tab with one line.
const double _smallTabHeight = 48;

/// `LargeTabHeight`: an icon over a label.
const double _largeTabHeight = 72;

/// `HorizontalTextPadding`.
const double _textPadding = 16;

/// `PrimaryNavigationTabTokens.ActiveIndicatorHeight`.
const double _indicatorHeight = 3;

/// The least width of an indicator as wide as its tab's content.
const double _minIndicatorWidth = 24;

/// One tab of an [M3ETabRow], as Compose's `Tab` and `LeadingIconTab`.
@immutable
class M3ETab {
  /// A tab with [text], an [icon], or the icon over the text.
  const M3ETab({this.text, this.icon, this.enabled = true})
    : leading = false,
      assert(text != null || icon != null, 'A tab needs a text or an icon.');

  /// A tab with [icon] before [text], Compose's `LeadingIconTab`.
  const M3ETab.leadingIcon({
    required Widget this.text,
    required Widget this.icon,
    this.enabled = true,
  }) : leading = true;

  /// The label, usually a [Text]. In `titleSmall`.
  final Widget? text;

  /// The icon, usually an [Icon] of 24.
  final Widget? icon;

  /// Whether [icon] is before [text] rather than over it.
  final bool leading;

  /// Whether the tab can be pressed. As in Compose, a disabled tab looks the
  /// same.
  final bool enabled;
}

/// Material's tabs, as Compose draws them: `PrimaryTabRow`,
/// `SecondaryTabRow` and their scrollable forms.
///
/// It works with a [TabController], its own or the [DefaultTabController]'s
/// above it, and so with a [TabBarView], as Flutter's [TabBar] does. What
/// differs from [TabBar] is Compose's: the indicator springs to the
/// selected tab and is 3 logical pixels high in both kinds, an unselected
/// tab's label has the selected one's colour unless [unselectedColor] is
/// given, a scrollable row's tabs are at least 90 wide, and labels wrap.
/// While a [TabBarView] is swiped, the tab nearest to the page is the
/// selected one, as with Compose's `pagerState.currentPage`.
///
/// It can be an [AppBar.bottom]. On its own it is as wide as its parent.
class M3ETabRow extends StatefulWidget implements PreferredSizeWidget {
  /// Compose's `PrimaryTabRow`: tabs of equal width that fill the row, for
  /// the main sections of a page. The indicator is as wide as the label.
  const M3ETabRow({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.containerColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.showDivider = true,
  }) : primary = true,
       scrollable = false,
       edgePadding = 0,
       minTabWidth = 0;

  /// Compose's `SecondaryTabRow`: tabs of equal width, for parts of a
  /// section. The indicator is as wide as the tab.
  const M3ETabRow.secondary({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.containerColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.showDivider = true,
  }) : primary = false,
       scrollable = false,
       edgePadding = 0,
       minTabWidth = 0;

  /// Compose's `PrimaryScrollableTabRow`: tabs as wide as their labels, at
  /// least [minTabWidth], that scroll sideways to keep the selected one in
  /// the middle.
  const M3ETabRow.scrollable({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.containerColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.showDivider = true,
    this.edgePadding = 52,
    this.minTabWidth = 90,
  }) : primary = true,
       scrollable = true;

  /// Compose's `SecondaryScrollableTabRow`.
  const M3ETabRow.secondaryScrollable({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
    this.containerColor,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.showDivider = true,
    this.edgePadding = 52,
    this.minTabWidth = 90,
  }) : primary = false,
       scrollable = true;

  /// The tabs, as many as the controller's [TabController.length].
  final List<M3ETab> tabs;

  /// Which tab is selected. By default the [DefaultTabController]'s above.
  final TabController? controller;

  /// Called with a tab's index when it is pressed, the selected one's too.
  final ValueChanged<int>? onTap;

  /// Behind the tabs. By default [ColorScheme.surface].
  final Color? containerColor;

  /// The selected tab's label and icon. By default [ColorScheme.primary] in
  /// a primary row and [ColorScheme.onSurface] in a secondary one.
  final Color? selectedColor;

  /// The other tabs' label and icon. By default [selectedColor], as
  /// Compose's; Material's guidelines use [ColorScheme.onSurfaceVariant].
  final Color? unselectedColor;

  /// The indicator. By default [ColorScheme.primary].
  final Color? indicatorColor;

  /// Whether a line runs along the row's bottom edge.
  final bool showDivider;

  /// The space before the first tab and after the last of a scrollable row.
  final double edgePadding;

  /// The least width of a scrollable row's tab.
  final double minTabWidth;

  /// Whether this is a primary row, with the indicator as wide as the label.
  final bool primary;

  /// Whether the row scrolls sideways.
  final bool scrollable;

  double get _minHeight =>
      tabs.any((tab) => !tab.leading && tab.text != null && tab.icon != null)
      ? _largeTabHeight
      : _smallTabHeight;

  @override
  Size get preferredSize => Size.fromHeight(_minHeight);

  @override
  State<M3ETabRow> createState() => _M3ETabRowState();
}

class _M3ETabRowState extends State<M3ETabRow> with TickerProviderStateMixin {
  TabController? _controller;
  int _selected = 0;

  final ScrollController _scroll = ScrollController();

  /// The indicator's start edge and width; null until the first layout.
  late final AnimationController _left = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _width = AnimationController.unbounded(
    vsync: this,
  );
  _TabPosition? _target;
  int? _scrolledTo;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateController();
  }

  @override
  void didUpdateWidget(M3ETabRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateController();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onController);
    _controller?.animation?.removeListener(_onController);
    _scroll.dispose();
    _left.dispose();
    _width.dispose();
    super.dispose();
  }

  void _updateController() {
    final controller =
        widget.controller ?? DefaultTabController.maybeOf(context);
    if (controller == null) {
      throw FlutterError(
        'No TabController for M3ETabRow.\n'
        'Pass one as its controller, or put a DefaultTabController above it.',
      );
    }
    assert(
      controller.length == widget.tabs.length,
      'The TabController has ${controller.length} tabs and the M3ETabRow '
      '${widget.tabs.length}.',
    );
    if (controller != _controller) {
      _controller?.removeListener(_onController);
      // Null once the old controller is disposed.
      _controller?.animation?.removeListener(_onController);
      _controller = controller;
      controller.addListener(_onController);
      controller.animation!.addListener(_onController);
    }
    _selected = _currentTab;
  }

  /// The tab pressed, or the one nearest to the page being swiped.
  int get _currentTab {
    final controller = _controller!;
    if (widget.tabs.isEmpty) return 0;
    final index = controller.indexIsChanging
        ? controller.index
        : controller.animation!.value.round();
    return index.clamp(0, widget.tabs.length - 1);
  }

  void _onController() {
    final selected = _currentTab;
    if (selected != _selected) setState(() => _selected = selected);
  }

  /// Called when a layout has put the selected tab at [target].
  void _onLayout(_TabPosition target) {
    if (target != _target) {
      final first = _target == null;
      _target = target;
      if (first || m3eReducedMotionOf(context)) {
        _left.value = target.left;
        _width.value = target.width;
      } else {
        final spring = M3EMotionScheme.of(context).defaultSpatial;
        m3eAnimateSpring(_left, target.left, spring);
        m3eAnimateSpring(_width, target.width, spring);
      }
    }
    if (widget.scrollable && _scrolledTo != _selected && _scroll.hasClients) {
      _scrolledTo = _selected;
      final position = _scroll.position;
      final centred =
          target.tabLeft + target.tabWidth / 2 - position.viewportDimension / 2;
      final offset = clampDouble(
        centred,
        0,
        math.max(0, position.maxScrollExtent),
      );
      if (offset == position.pixels) return;
      if (m3eReducedMotionOf(context)) {
        position.jumpTo(offset);
      } else {
        final curve = M3ESpringCurve(
          M3EMotionScheme.of(context).defaultSpatial,
        );
        position.animateTo(offset, duration: curve.duration, curve: curve);
      }
    }
  }

  void _press(int index) {
    _controller!.animateTo(index);
    widget.onTap?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final selectedColor =
        widget.selectedColor ??
        (widget.primary ? scheme.primary : scheme.onSurface);
    final unselectedColor = widget.unselectedColor ?? selectedColor;
    final localizations = MaterialLocalizations.of(context);

    Widget row = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: _TabRowLayout(
        selected: _selected,
        minHeight: widget._minHeight,
        minTabWidth: widget.minTabWidth,
        edgePadding: widget.edgePadding,
        scrollable: widget.scrollable,
        matchContent: widget.primary,
        left: _left,
        width: _width,
        indicatorColor: widget.indicatorColor ?? scheme.primary,
        textDirection: Directionality.of(context),
        onLayout: _onLayout,
        children: [
          for (final (index, tab) in widget.tabs.indexed)
            _TabButton(
              tab: tab,
              selected: index == _selected,
              color: index == _selected ? selectedColor : unselectedColor,
              rippleColor: selectedColor,
              label: kIsWeb
                  ? null
                  : localizations.tabLabel(
                      tabIndex: index + 1,
                      tabCount: widget.tabs.length,
                    ),
              onPressed: tab.enabled ? () => _press(index) : null,
            ),
        ],
      ),
    );
    if (widget.scrollable) {
      row = SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: row,
      );
    }
    return Material(
      color: widget.containerColor ?? scheme.surface,
      child: Stack(
        children: [
          if (widget.showDivider)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Divider(height: 1, thickness: 1),
            ),
          // Fills the width: a scrollable row with few tabs starts at the
          // start edge.
          Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: row,
          ),
        ],
      ),
    );
  }
}

/// A tab: its press, colour and semantics.
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.color,
    required this.rippleColor,
    required this.label,
    required this.onPressed,
  });

  final M3ETab tab;
  final bool selected;
  final Color color;
  final Color rippleColor;
  final String? label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final motion = M3EMotionScheme.of(context);
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        enabled: onPressed != null,
        label: label,
        child: InkWell(
          onTap: onPressed,
          splashColor: rippleColor.withValues(alpha: 0.1),
          highlightColor: Colors.transparent,
          hoverColor: rippleColor.withValues(alpha: m3eHoverStateLayerOpacity),
          focusColor: rippleColor.withValues(alpha: m3eFocusStateLayerOpacity),
          child: M3ESpringTweenBuilder<Color?>(
            tween: M3EColorTween(end: color),
            spring: m3eReducedMotionOf(context)
                ? null
                : selected
                ? motion.defaultEffects
                : motion.fastEffects,
            builder: (context, color, child) => IconTheme.merge(
              data: IconThemeData(color: color, size: 24),
              child: DefaultTextStyle(
                style: Theme.of(context).textTheme.titleSmall!
                    .copyWith(color: color),
                textAlign: TextAlign.center,
                child: child!,
              ),
            ),
            child: _content(context),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final text = tab.text;
    final icon = tab.icon;
    if (text != null && icon != null && !tab.leading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: _textPadding),
        // In a row that a label of two lines makes taller, the other tabs
        // keep their own height, in the middle.
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: _IconOverText(
            // IconDistanceFromBaseline, in sp.
            iconDistance: MediaQuery.textScalerOf(context).scale(20),
            children: [icon, text],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _textPadding),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: text == null || icon == null
            ? text ?? icon!
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  icon,
                  Flexible(child: text),
                ],
              ),
      ),
    );
  }
}

class _IconTextParentData extends ContainerBoxParentData<RenderBox> {}

/// `TabBaselineLayout`: the icon over the text, placed by the text's
/// baselines.
class _IconOverText extends MultiChildRenderObjectWidget {
  const _IconOverText({required this.iconDistance, required super.children});

  final double iconDistance;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderIconOverText(iconDistance);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIconOverText renderObject,
  ) => renderObject.iconDistance = iconDistance;
}

class _RenderIconOverText extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _IconTextParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _IconTextParentData> {
  _RenderIconOverText(this._iconDistance);

  /// From the icon's bottom to the first baseline.
  double _iconDistance;
  set iconDistance(double value) {
    if (value == _iconDistance) return;
    _iconDistance = value;
    markNeedsLayout();
  }

  RenderBox get _icon => firstChild!;
  RenderBox get _text => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _IconTextParentData) {
      child.parentData = _IconTextParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _icon.getMinIntrinsicWidth(double.infinity),
    _text.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => math.max(
    _icon.getMaxIntrinsicWidth(double.infinity),
    _text.getMaxIntrinsicWidth(double.infinity),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    _largeTabHeight,
    _icon.getMaxIntrinsicHeight(width) +
        _text.getMaxIntrinsicHeight(width) +
        _iconDistance,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    return _size(
      constraints,
      _icon.getDryLayout(loose),
      _text.getDryLayout(loose),
    );
  }

  Size _size(BoxConstraints constraints, Size icon, Size text) =>
      constraints.constrain(
        Size(
          math.max(icon.width, text.width),
          math.max(_largeTabHeight, icon.height + text.height + _iconDistance),
        ),
      );

  @override
  void performLayout() {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    _icon.layout(loose, parentUsesSize: true);
    _text.layout(loose, parentUsesSize: true);
    size = _size(constraints, _icon.size, _text.size);
    final height = _text.size.height;
    final first =
        _text.getDistanceToBaseline(TextBaseline.alphabetic) ?? height;
    // Flutter gives the first baseline alone. With one style throughout, the
    // last line is as far above the bottom as the first is, so the space
    // below the last baseline follows from the height of one line.
    final line = _text.getMaxIntrinsicHeight(double.infinity);
    final below = line - first;
    final oneLine = height < line * 1.5;
    // SingleLineTextBaselineWithIcon or DoubleLineTextBaselineWithIcon.
    final textTop =
        size.height - (height - below) - (oneLine ? 14 : 6) - _indicatorHeight;
    _parentData(_text).offset = Offset(
      (size.width - _text.size.width) / 2,
      textTop,
    );
    _parentData(_icon).offset = Offset(
      (size.width - _icon.size.width) / 2,
      textTop + first - _iconDistance - _icon.size.height,
    );
  }

  _IconTextParentData _parentData(RenderBox child) =>
      child.parentData! as _IconTextParentData;

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Where the indicator goes for a tab, from the row's start edge: Compose's
/// `TabPosition`.
@immutable
class _TabPosition {
  const _TabPosition(this.left, this.width, this.tabLeft, this.tabWidth);

  final double left;
  final double width;
  final double tabLeft;
  final double tabWidth;

  @override
  bool operator ==(Object other) =>
      other is _TabPosition &&
      other.left == left &&
      other.width == width &&
      other.tabLeft == tabLeft &&
      other.tabWidth == tabWidth;

  @override
  int get hashCode => Object.hash(left, width, tabLeft, tabWidth);
}

typedef _TabRowLayoutCallback = void Function(_TabPosition selected);

/// Lays the tabs out and draws the indicator over them.
class _TabRowLayout extends MultiChildRenderObjectWidget {
  const _TabRowLayout({
    required this.selected,
    required this.minHeight,
    required this.minTabWidth,
    required this.edgePadding,
    required this.scrollable,
    required this.matchContent,
    required this.left,
    required this.width,
    required this.indicatorColor,
    required this.textDirection,
    required this.onLayout,
    required super.children,
  });

  final int selected;
  final double minHeight;
  final double minTabWidth;
  final double edgePadding;
  final bool scrollable;
  final bool matchContent;
  final Animation<double> left;
  final Animation<double> width;
  final Color indicatorColor;
  final TextDirection textDirection;
  final _TabRowLayoutCallback onLayout;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTabRow(this, left, width);

  @override
  void updateRenderObject(BuildContext context, _RenderTabRow renderObject) =>
      renderObject.config = this;
}

class _TabParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTabRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabParentData> {
  _RenderTabRow(this._config, this._left, this._width);

  final Animation<double> _left;
  final Animation<double> _width;

  _TabRowLayout _config;
  set config(_TabRowLayout value) {
    _config = value;
    markNeedsLayout();
  }

  _TabPosition? _position;
  bool _reported = false;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabParentData) {
      child.parentData = _TabParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _left.addListener(markNeedsPaint);
    _width.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _left.removeListener(markNeedsPaint);
    _width.removeListener(markNeedsPaint);
    super.detach();
  }

  List<double> _tabWidths(double maxWidth) {
    final children = getChildrenAsList();
    if (!_config.scrollable && maxWidth.isFinite) {
      return List.filled(children.length, maxWidth / children.length);
    }
    final widths = [
      for (final child in children)
        math.max(
          _config.minTabWidth,
          child.getMaxIntrinsicWidth(double.infinity),
        ),
    ];
    // Equal tabs in an unbounded width are all as wide as the widest.
    return _config.scrollable || widths.isEmpty
        ? widths
        : List.filled(widths.length, widths.reduce(math.max));
  }

  double _rowHeight(List<double> widths) {
    var height = _config.minHeight;
    for (final (index, child) in getChildrenAsList().indexed) {
      height = math.max(height, child.getMaxIntrinsicHeight(widths[index]));
    }
    return height;
  }

  double _rowWidth(List<double> widths) =>
      widths.fold(_config.edgePadding * 2, (sum, width) => sum + width);

  Size _size(BoxConstraints constraints, List<double> widths) =>
      constraints.constrain(Size(_rowWidth(widths), _rowHeight(widths)));

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _rowWidth(_tabWidths(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _rowHeight(_tabWidths(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _size(constraints, _tabWidths(constraints.maxWidth));

  @override
  void performLayout() {
    final widths = _tabWidths(constraints.maxWidth);
    size = _size(constraints, widths);
    final rtl = _config.textDirection == TextDirection.rtl;
    var left = _config.edgePadding;
    _TabPosition? position;
    for (final (index, child) in getChildrenAsList().indexed) {
      final width = widths[index];
      child.layout(BoxConstraints.tightFor(width: width, height: size.height));
      (child.parentData! as _TabParentData).offset = Offset(
        rtl ? size.width - left - width : left,
        0,
      );
      if (index == _config.selected) {
        final content = _config.matchContent
            ? math.max(
                math.min(child.getMaxIntrinsicWidth(double.infinity), width) -
                    _textPadding * 2,
                _minIndicatorWidth,
              )
            : width;
        // PrimaryTabRow centres the indicator in the tab.
        position = _TabPosition(
          left + (width - content) / 2,
          content,
          left,
          width,
        );
      }
      left += width;
    }
    _position = position;
    if (position == null) return;
    // The springs start after the frame, as Compose launches them from its
    // measure pass.
    if (!_reported) {
      _reported = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _reported = false;
        final position = _position;
        if (attached && position != null) {
          _hasIndicator = true;
          _config.onLayout(position);
        }
      });
    }
  }

  /// Whether the animations have a value; the first frame draws the
  /// indicator at the selected tab.
  bool _hasIndicator = false;

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
    final position = _position;
    if (position == null) return;
    final width = math.max(0.0, _hasIndicator ? _width.value : position.width);
    final start = _hasIndicator ? _left.value : position.left;
    final rect = Rect.fromLTWH(
      _config.textDirection == TextDirection.rtl
          ? size.width - start - width
          : start,
      size.height - _indicatorHeight,
      width,
      _indicatorHeight,
    ).shift(offset);
    final paint = Paint()..color = _config.indicatorColor;
    if (_config.matchContent) {
      // ActiveIndicatorShape: 3dp corners, which a 3dp bar halves.
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)).scaleRadii(),
        paint,
      );
    } else {
      context.canvas.drawRect(rect, paint);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
