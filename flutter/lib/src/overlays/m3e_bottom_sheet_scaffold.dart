// Copyright 2023 The Android Open Source Project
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
// BottomSheetScaffold.kt and SheetDefaults.kt, and the settling of
// foundation's AnchoredDraggable.kt.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show clampDouble;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:material_ui/material_ui.dart';

import '../platform/m3e_compose_strings.dart';
import '../primitives/m3e_touch_target.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
import 'm3e_snack_bar_host.dart';

/// Where the sheet of an [M3EBottomSheetScaffold] is, or is going: Compose's
/// `SheetValue`.
enum M3ESheetValue {
  /// Out of sight, below the bottom edge.
  hidden,

  /// Showing its top, [M3EBottomSheetScaffold.peekHeight] of it.
  partiallyExpanded,

  /// Showing all of it.
  expanded,
}

/// A page with a sheet that stays at its bottom edge, Compose's
/// `BottomSheetScaffold`: a player over a library, or results over a map.
///
/// The sheet peeks out by [peekHeight], and is dragged, or its handle
/// tapped, to show all of it. The page behind stays in use. For a sheet that
/// asks for something and goes, use `showM3EBottomSheet`.
///
/// The sheet is as tall as its content, up to the status bar. A list in it
/// scrolls once the sheet is expanded, and drags the sheet down from its
/// top, when it has the controller that [sheetBuilder] is given:
///
/// ```dart
/// M3EBottomSheetScaffold(
///   sheetBuilder: (context, scrollController) => ListView(
///     controller: scrollController,
///     children: tracks,
///   ),
///   body: const LibraryPage(),
/// )
/// ```
///
/// Move the sheet from elsewhere with [M3EBottomSheetScaffoldState], through
/// a [GlobalKey] or [of].
///
/// It has an [M3ESnackBarHost] of its own, whose snack bars sit above the
/// peeking sheet: show them from a context inside it.
class M3EBottomSheetScaffold extends StatefulWidget {
  /// Creates a page of [body] with a sheet.
  const M3EBottomSheetScaffold({
    super.key,
    required this.sheetBuilder,
    this.initialValue = M3ESheetValue.partiallyExpanded,
    this.enabledValues = const {
      M3ESheetValue.partiallyExpanded,
      M3ESheetValue.expanded,
    },
    this.onValueChanged,
    this.peekHeight = 56,
    this.sheetMaxWidth = 640,
    this.sheetShape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    this.sheetColor,
    this.sheetElevation = 1,
    this.showDragHandle = true,
    this.dragHandle,
    this.swipeEnabled = true,
    this.appBar,
    this.backgroundColor,
    required this.body,
  }) : assert(peekHeight > 0);

  /// Builds the sheet's content, below its handle. Give the controller to
  /// the content's list, if it has one.
  final ScrollableWidgetBuilder sheetBuilder;

  /// Where the sheet is at first. One of [enabledValues].
  final M3ESheetValue initialValue;

  /// Where the sheet can rest. [M3ESheetValue.expanded] is always one; add
  /// [M3ESheetValue.hidden] for a sheet that can be put away.
  final Set<M3ESheetValue> enabledValues;

  /// Called when the sheet has come to rest somewhere else.
  final ValueChanged<M3ESheetValue>? onValueChanged;

  /// How much of the sheet shows while it is partially expanded, from the
  /// window's bottom edge: add the system navigation bar's height
  /// (`MediaQuery.viewPaddingOf(context).bottom`) to clear it.
  final double peekHeight;

  /// The widest the sheet gets; it is centred in a wider window.
  final double sheetMaxWidth;

  /// The sheet's shape.
  final ShapeBorder sheetShape;

  /// The sheet's colour. By default [ColorScheme.surfaceContainerLow].
  final Color? sheetColor;

  /// The sheet's elevation.
  final double sheetElevation;

  /// Whether the sheet has a handle at its top. Without one, give people who
  /// can't drag another way to move the sheet.
  final bool showDragHandle;

  /// What the handle looks like, in place of Material's 32 by 4 bar.
  final Widget? dragHandle;

  /// Whether the sheet can be dragged. A tap on the handle moves it either
  /// way.
  final bool swipeEnabled;

  /// The page's app bar. An expanded sheet may cover it.
  final PreferredSizeWidget? appBar;

  /// The page's colour. By default [ColorScheme.surface].
  final Color? backgroundColor;

  /// The page. Its [MediaQueryData.padding] has [peekHeight] at the bottom,
  /// which a [ListView] or a [SafeArea] keeps clear by itself.
  final Widget body;

  /// The state of the nearest scaffold around [context]. Throws when there
  /// is none.
  static M3EBottomSheetScaffoldState of(BuildContext context) {
    final state = maybeOf(context);
    if (state == null) {
      throw FlutterError.fromParts([
        ErrorSummary('No M3EBottomSheetScaffold found.'),
        ErrorDescription(
          'M3EBottomSheetScaffold.of needs one above the context it is given.',
        ),
        context.describeElement('The context was'),
      ]);
    }
    return state;
  }

  /// The state of the nearest scaffold around [context], or null when there
  /// is none.
  static M3EBottomSheetScaffoldState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<M3EBottomSheetScaffoldState>();

  @override
  State<M3EBottomSheetScaffold> createState() => M3EBottomSheetScaffoldState();
}

/// The state of an [M3EBottomSheetScaffold], to move its sheet: Compose's
/// `SheetState`.
class M3EBottomSheetScaffoldState extends State<M3EBottomSheetScaffold>
    with SingleTickerProviderStateMixin {
  /// `BottomSheetDefaults.PositionalThreshold`.
  static const double _positionalThreshold = 56;

  /// `BottomSheetDefaults.VelocityThreshold`, a second.
  static const double _flingVelocity = 125;

  /// How much of the sheet shows, while it is [_moving].
  late final AnimationController _shown = AnimationController.unbounded(
    vsync: this,
  );
  late final _SheetScrollController _scrollController = _SheetScrollController(
    this,
  );

  /// Whether the sheet is dragged or on its way, rather than at rest at
  /// [value], where it follows the layout.
  bool _moving = false;
  bool _dragging = false;
  double _sheetHeight = 0;

  late M3ESheetValue _value = widget.initialValue;
  late M3ESheetValue _target = widget.initialValue;

  /// Where the sheet rests. It changes when the sheet has come to rest
  /// somewhere else.
  M3ESheetValue get value => _resolve(_value);

  /// Where the sheet is going, or where it would go if let go of now;
  /// [value] while it is at rest.
  M3ESheetValue get targetValue => !_moving
      ? value
      : _dragging
      ? _targetFor(0)
      : _resolve(_target);

  /// Whether any of the sheet shows.
  bool get isVisible => _moving || value != M3ESheetValue.hidden;

  @override
  void initState() {
    super.initState();
    assert(
      widget.enabledValues.contains(M3ESheetValue.expanded),
      'enabledValues must have M3ESheetValue.expanded.',
    );
    assert(
      widget.enabledValues.contains(widget.initialValue),
      'initialValue must be one of enabledValues.',
    );
  }

  @override
  void didUpdateWidget(M3EBottomSheetScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Its recognizer goes, and with it the end of the drag. After the build,
    // as onValueChanged may be called at once.
    if (!widget.swipeEnabled && _dragging) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !widget.swipeEnabled && _dragging) _settle(0);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _shown.dispose();
    super.dispose();
  }

  /// Shows all of the sheet, and completes when it has stopped.
  Future<void> expand() => _animateTo(
    M3ESheetValue.expanded,
    M3EMotionScheme.of(context).defaultSpatial,
  );

  /// Lets the sheet peek out, and completes when it has stopped.
  /// [M3ESheetValue.partiallyExpanded] must be one of
  /// [M3EBottomSheetScaffold.enabledValues].
  Future<void> partialExpand() {
    assert(widget.enabledValues.contains(M3ESheetValue.partiallyExpanded));
    return _animateTo(
      M3ESheetValue.partiallyExpanded,
      M3EMotionScheme.of(context).fastEffects,
    );
  }

  /// Brings a hidden sheet back: peeking out if it can, or else expanded.
  Future<void> show() => _animateTo(
    M3ESheetValue.partiallyExpanded,
    M3EMotionScheme.of(context).defaultSpatial,
  );

  /// Puts the sheet away, and completes when it has gone.
  /// [M3ESheetValue.hidden] must be one of
  /// [M3EBottomSheetScaffold.enabledValues].
  Future<void> hide() {
    assert(widget.enabledValues.contains(M3ESheetValue.hidden));
    return _animateTo(
      M3ESheetValue.hidden,
      M3EMotionScheme.of(context).fastEffects,
    );
  }

  /// How much of the sheet shows at [value], or null where it can't rest.
  double? _anchor(M3ESheetValue value) => switch (value) {
    M3ESheetValue.expanded => _sheetHeight,
    _ when !widget.enabledValues.contains(value) => null,
    M3ESheetValue.hidden => 0,
    // A sheet no taller than its peek has all of it showing.
    M3ESheetValue.partiallyExpanded =>
      // Until the layout has told, it is taken to be taller.
      _sheetHeight == 0 || widget.peekHeight < _sheetHeight
          ? widget.peekHeight
          : null,
  };

  /// [value], or the nearest to it where the sheet can rest.
  M3ESheetValue _resolve(M3ESheetValue value) =>
      _anchor(value) != null ? value : M3ESheetValue.expanded;

  double get _shownNow => _moving ? _shown.value : _anchor(value)!;

  bool get _canMove =>
      M3ESheetValue.values.where((value) => _anchor(value) != null).length > 1;

  /// The anchors' `computeTarget`, for a sheet let go of at [velocity],
  /// upwards.
  M3ESheetValue _targetFor(double velocity) {
    final shown = _shownNow;
    M3ESheetValue? below;
    M3ESheetValue? above;
    // In the order of their heights.
    for (final value in M3ESheetValue.values) {
      final anchor = _anchor(value);
      if (anchor == null) continue;
      if (anchor <= shown) below = value;
      if (anchor >= shown) above ??= value;
    }
    below ??= above;
    above ??= below;
    final fromBelow = (shown - _anchor(below!)!).abs();
    final fromAbove = (_anchor(above!)! - shown).abs();
    if (velocity == 0) return fromBelow < fromAbove ? below : above;
    if (velocity.abs() >= _flingVelocity) return velocity > 0 ? above : below;
    return velocity > 0
        ? (fromBelow >= _positionalThreshold ? above : below)
        : (fromAbove >= _positionalThreshold ? below : above);
  }

  /// Moves the sheet up by [delta], as far as it goes, and returns how far.
  double _dragBy(double delta) {
    final from = _shownNow;
    final lowest = M3ESheetValue.values.map(_anchor).nonNulls.first;
    final to = clampDouble(from + delta, lowest, _sheetHeight);
    if (to == from) return 0;
    _startDrag();
    _shown.value = to;
    return to - from;
  }

  /// Takes hold of the sheet where it is, also on its way somewhere.
  void _startDrag() {
    if (_dragging) return;
    _shown.value = _shownNow;
    setState(() => _moving = _dragging = true);
  }

  /// Lets go of the sheet at [velocity], upwards.
  void _settle(double velocity) {
    unawaited(
      _animateTo(
        _targetFor(velocity),
        M3EMotionScheme.of(context).defaultSpatial,
        velocity: velocity,
      ),
    );
  }

  Future<void> _animateTo(
    M3ESheetValue to,
    SpringDescription spring, {
    double? velocity,
  }) async {
    final target = _resolve(to);
    if (!_moving && target == value) return;
    final from = _shownNow;
    final speed = velocity ?? (_shown.isAnimating ? _shown.velocity : 0.0);
    setState(() {
      _moving = true;
      _dragging = false;
      _target = target;
    });
    if (m3eReducedMotionOf(context)) {
      _shown.stop();
    } else {
      try {
        await m3eAnimateSpring(
          _shown,
          _anchor(target)!,
          spring,
          from: from,
          velocity: speed,
        ).orCancel;
      } on TickerCanceled {
        // Caught, sent elsewhere, or gone.
        return;
      }
      if (!mounted) return;
    }
    final before = value;
    setState(() {
      _moving = false;
      _value = target;
    });
    if (value != before) widget.onValueChanged?.call(value);
  }

  /// Takes the sheet's height from the layout. At rest the sheet is placed
  /// by it at once; on its way, it is sent on to where its target is now.
  void _onSheetHeight(double height) {
    if (height == _sheetHeight) return;
    final before = value;
    _sheetHeight = height;
    final changed = value != before;
    if (!changed && (!_moving || _dragging)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The handle says where the sheet is.
      if (changed) setState(() {});
      if (!_moving || _dragging) return;
      unawaited(
        _animateTo(_target, M3EMotionScheme.of(context).defaultSpatial),
      );
    });
  }

  void _onHandleTap() {
    if (!_canMove) return;
    unawaited(switch (value) {
      M3ESheetValue.partiallyExpanded => expand(),
      M3ESheetValue.hidden => show(),
      M3ESheetValue.expanded =>
        widget.enabledValues.contains(M3ESheetValue.hidden)
            ? hide()
            : partialExpand(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return AnimatedBuilder(
      animation: _shown,
      builder: (context, child) => M3ESnackBarHost(
        // Above the peeking sheet, and with it as it is dragged; over an
        // expanded one.
        bottomClearance:
            16 +
            (_value == M3ESheetValue.partiallyExpanded
                ? math.max(
                    0,
                    (_moving ? _shown.value : widget.peekHeight) -
                        media.viewPadding.bottom,
                  )
                : 0),
        child: child!,
      ),
      child: ClipRect(
        child: CustomMultiChildLayout(
          delegate: _ScaffoldLayout(this, topInset: media.viewPadding.top),
          children: [
            LayoutId(id: _Slot.page, child: _buildPage(media)),
            LayoutId(
              id: _Slot.sheet,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: RepaintBoundary(child: _buildSheet(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(MediaQueryData media) => MediaQuery(
    data: media.copyWith(
      padding: media.padding.copyWith(
        // The keyboard covers the sheet, and the page ends above it.
        bottom: math.max(
          media.padding.bottom,
          widget.peekHeight - media.viewInsets.bottom,
        ),
      ),
    ),
    child: Scaffold(
      appBar: widget.appBar,
      backgroundColor:
          widget.backgroundColor ?? Theme.of(context).colorScheme.surface,
      body: widget.body,
    ),
  );

  Widget _buildSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showDragHandle) _buildHandle(context),
        Flexible(
          child: Builder(
            builder: (context) =>
                widget.sheetBuilder(context, _scrollController),
          ),
        ),
      ],
    );
    // verticalScaleUp and verticalScaleDown: a sheet that springs past its
    // height is stretched to the bottom edge, and its content is not.
    content = _stretched(content, (stretch) => 1 / stretch);
    Widget sheet = Material(
      color: widget.sheetColor ?? scheme.surfaceContainerLow,
      elevation: widget.sheetElevation,
      shape: widget.sheetShape,
      clipBehavior: Clip.antiAlias,
      child: content,
    );
    if (widget.swipeEnabled) {
      sheet = GestureDetector(
        excludeFromSemantics: true,
        onVerticalDragStart: (_) => _startDrag(),
        onVerticalDragUpdate: (details) => _dragBy(-details.primaryDelta!),
        onVerticalDragEnd: (details) =>
            _settle(-(details.primaryVelocity ?? 0)),
        child: sheet,
      );
    }
    final hidden = !isVisible;
    return Visibility.maintain(
      // Not even its shadow shows.
      visible: !hidden,
      child: ExcludeFocus(
        excluding: hidden,
        child: FocusTraversalGroup(
          child: _stretched(sheet, (stretch) => stretch),
        ),
      ),
    );
  }

  Widget _stretched(Widget child, double Function(double stretch) scale) =>
      AnimatedBuilder(
        animation: _shown,
        builder: (context, child) {
          final stretch = _moving && _sheetHeight > 0
              ? math.max(1.0, _shown.value / _sheetHeight)
              : 1.0;
          return Transform(
            alignment: Alignment.topCenter,
            transform: Matrix4.diagonal3Values(1, scale(stretch), 1),
            child: child,
          );
        },
        child: child,
      );

  Widget _buildHandle(BuildContext context) {
    final label = ComposeString.bottomSheetDragHandle.of(context);
    final enabled = widget.enabledValues;
    final expanded = value == M3ESheetValue.expanded;
    return Center(
      heightFactor: 1,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        expanded: expanded,
        onExpand: expanded ? null : expand,
        onCollapse:
            expanded && enabled.contains(M3ESheetValue.partiallyExpanded)
            ? partialExpand
            : null,
        onDismiss: enabled.contains(M3ESheetValue.hidden) ? hide : null,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: M3ETouchTarget(
            minSize: M3ETouchTarget.minSizeOf(context),
            child: InkWell(
              onTap: _onHandleTap,
              child:
                  widget.dragHandle ??
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    child: SizedBox(
                      width: 32,
                      height: 4,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          shape: const StadiumBorder(),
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

enum _Slot { page, sheet }

/// BottomSheetScaffoldLayout: the page, and the sheet over it, as far up as
/// it shows.
class _ScaffoldLayout extends MultiChildLayoutDelegate {
  _ScaffoldLayout(this.state, {required this.topInset})
    : super(relayout: state._shown);

  final M3EBottomSheetScaffoldState state;

  /// The status bar, which the sheet stops below.
  final double topInset;

  @override
  void performLayout(Size size) {
    layoutChild(_Slot.page, BoxConstraints.tight(size));
    positionChild(_Slot.page, Offset.zero);
    final width = math.min(size.width, state.widget.sheetMaxWidth);
    final maxHeight = math.max(0.0, size.height - topInset);
    final sheet = layoutChild(
      _Slot.sheet,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        minHeight: math.min(state.widget.peekHeight, maxHeight),
        maxHeight: maxHeight,
      ),
    );
    state._onSheetHeight(sheet.height);
    positionChild(
      _Slot.sheet,
      Offset((size.width - width) / 2, size.height - state._shownNow),
    );
  }

  @override
  bool shouldRelayout(_ScaffoldLayout oldDelegate) => true;
}

/// Hands the drags of the sheet's list to the sheet:
/// ConsumeSwipeWithinBottomSheetBoundsNestedScrollConnection.
class _SheetScrollController extends ScrollController {
  _SheetScrollController(this.sheet);

  final M3EBottomSheetScaffoldState sheet;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    sheet: sheet,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  final M3EBottomSheetScaffoldState sheet;

  bool get _enabled => sheet.widget.swipeEnabled;

  /// A finger's move, downwards. Upwards the sheet goes first and then the
  /// list; downwards the list, and then the sheet.
  @override
  void applyUserOffset(double delta) {
    if (!_enabled) return super.applyUserOffset(delta);
    var rest = delta;
    if (delta > 0) {
      final list = math.min(delta, math.max(0.0, pixels - minScrollExtent));
      if (list > 0) super.applyUserOffset(list);
      rest -= list;
    }
    rest += sheet._dragBy(-rest);
    if (rest.abs() > precisionErrorTolerance) super.applyUserOffset(rest);
  }

  /// The end of a drag at [velocity], upwards, and other settling.
  @override
  void goBallistic(double velocity) {
    if (_enabled && activity is DragScrollActivity && sheet._dragging) {
      // onPreFling and onPostFling: a list that isn't at its top takes a
      // fling downwards.
      final listTakes = velocity < 0 && pixels > minScrollExtent;
      sheet._settle(listTakes ? 0 : velocity);
      super.goBallistic(listTakes ? velocity : 0);
      return;
    }
    super.goBallistic(velocity);
  }
}
