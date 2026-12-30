// Copyright 2024 The Android Open Source Project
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
// Carousel.kt, CarouselState.kt and CarouselItemScope.kt.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import 'm3e_carousel_keylines.dart';

/// Builds the content of a carousel's item [index]. It fills the item, as
/// wide as a large one, and shows its middle while the item is narrow;
/// [info] tells how much of it shows.
typedef M3ECarouselItemBuilder = Widget Function(
  BuildContext context,
  int index,
  M3ECarouselItemInfo info,
);

/// How much of a carousel's item shows as the carousel is scrolled:
/// Compose's `CarouselItemDrawInfo`. A [Listenable] of the scrolling, for a
/// caption that fades with its item:
///
/// ```dart
/// ListenableBuilder(
///   listenable: info,
///   builder: (context, child) => Opacity(
///     opacity: info.shownFraction,
///     // A screen reader still says it of an item too narrow to show it.
///     alwaysIncludeSemantics: true,
///     child: Transform.translate(offset: Offset(info.inset, 0), child: child),
///   ),
///   child: const Text('Coast'),
/// )
/// ```
abstract interface class M3ECarouselItemInfo implements Listenable {
  /// How wide the part that shows is.
  double get size;

  /// The narrowest an item is while the carousel rests.
  double get minSize;

  /// The width of an item that shows whole.
  double get maxSize;

  /// How far along [size] is from [minSize], 0, to [maxSize], 1.
  double get shownFraction;

  /// How far to move something at the item's own start so that it is at the
  /// start of the part that shows: to the right, or from right to left to
  /// the left.
  double get inset;
}

/// Scrolls an [M3ECarousel], and tells which item it is at: Compose's
/// `CarouselState`.
class M3ECarouselController extends ChangeNotifier {
  /// Creates a controller of a carousel that starts at [initialItem].
  M3ECarouselController({this.initialItem = 0}) : _current = initialItem;

  /// The item the carousel starts at.
  final int initialItem;

  int _current;
  _M3ECarouselState? _carousel;

  /// The item in its place, or the one nearest to it while the carousel is
  /// scrolled.
  int get currentItem => _current;

  void _setCurrent(int item) {
    if (item == _current) return;
    _current = item;
    notifyListeners();
  }

  /// Scrolls to [item] on Compose's snapping spring; at once when the user
  /// has asked for less motion.
  Future<void> animateToItem(int item) async =>
      _carousel?._scrollTo(item, animated: true);

  /// Goes to [item] at once.
  void jumpToItem(int item) => _carousel?._scrollTo(item, animated: false);
}

enum _Variant { multiBrowse, centeredHero, uncontained }

/// Compose's carousels: items side by side, which grow as they come to
/// their place and narrow as they leave it, with the sizes Compose gives
/// them. (Flutter's `CarouselView` takes weights for them instead.)
///
/// A flick goes to the next item, but in [M3ECarousel.uncontained], which
/// scrolls freely. Give it a height: it takes its parent's.
///
/// ```dart
/// SizedBox(
///   height: 200,
///   child: M3ECarousel.multiBrowse(
///     preferredItemWidth: 186,
///     itemSpacing: 8,
///     itemCount: albums.length,
///     itemBuilder: (context, index, info) =>
///         Image(image: albums[index].cover, fit: BoxFit.cover),
///   ),
/// )
/// ```
class M3ECarousel extends StatefulWidget {
  /// Large, medium and small items, for many of them to be seen at once:
  /// Compose's `HorizontalMultiBrowseCarousel`.
  const M3ECarousel.multiBrowse({
    super.key,
    required double this.preferredItemWidth,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.onItemChanged,
    this.itemSpacing = 0,
    this.contentPadding = 0,
    this.minSmallItemWidth = 40,
    this.maxSmallItemWidth = 56,
    this.itemBorderRadius = const BorderRadius.all(Radius.circular(28)),
    this.semanticLabel,
  }) : _variant = _Variant.multiBrowse,
       assert(preferredItemWidth > 0),
       assert(itemCount >= 0),
       assert(minSmallItemWidth <= maxSmallItemWidth);

  /// A large item between two small ones, for one to be seen first:
  /// Compose's `HorizontalCenteredHeroCarousel`. The large one is as wide as
  /// fits, or as [preferredItemWidth], with more than one where there is
  /// room.
  const M3ECarousel.centeredHero({
    super.key,
    this.preferredItemWidth,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.onItemChanged,
    this.itemSpacing = 0,
    this.contentPadding = 0,
    this.minSmallItemWidth = 40,
    this.maxSmallItemWidth = 56,
    this.itemBorderRadius = const BorderRadius.all(Radius.circular(28)),
    this.semanticLabel,
  }) : _variant = _Variant.centeredHero,
       assert(preferredItemWidth == null || preferredItemWidth > 0),
       assert(itemCount >= 0),
       assert(minSmallItemWidth <= maxSmallItemWidth);

  /// Items of one width that scroll freely, the last cut off by the edge:
  /// Compose's `HorizontalUncontainedCarousel`.
  const M3ECarousel.uncontained({
    super.key,
    required double itemWidth,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.onItemChanged,
    this.itemSpacing = 0,
    this.contentPadding = 0,
    this.itemBorderRadius = const BorderRadius.all(Radius.circular(28)),
    this.semanticLabel,
  }) : _variant = _Variant.uncontained,
       preferredItemWidth = itemWidth,
       minSmallItemWidth = 40,
       maxSmallItemWidth = 56,
       assert(itemWidth > 0),
       assert(itemCount >= 0);

  final _Variant _variant;

  /// How wide a large item should be. Items are made a little wider or
  /// narrower so that they fill the carousel. Null for as wide as fits.
  final double? preferredItemWidth;

  /// How many items there are.
  final int itemCount;

  /// Builds an item's content. Only the items near those in sight are built.
  final M3ECarouselItemBuilder itemBuilder;

  /// Scrolls the carousel from code.
  final M3ECarouselController? controller;

  /// Called with the item in its place as it changes.
  final ValueChanged<int>? onItemChanged;

  /// The room between items.
  final double itemSpacing;

  /// The room before the first item and after the last.
  final double contentPadding;

  /// The narrowest a small item may be.
  final double minSmallItemWidth;

  /// The widest a small item may be.
  final double maxSmallItemWidth;

  /// The corners of the part of an item that shows: Compose's `maskClip`,
  /// which its samples give `MaterialTheme.shapes.extraLarge`.
  final BorderRadius itemBorderRadius;

  /// What the carousel shows, for a screen reader.
  final String? semanticLabel;

  @override
  State<M3ECarousel> createState() => _M3ECarouselState();
}

class _M3ECarouselState extends State<M3ECarousel> {
  late final ScrollController _scroll = ScrollController(
    onAttach: (position) => position.addListener(_onScroll),
    onDetach: (position) => position.removeListener(_onScroll),
  );
  late final _SnapPhysics _physics = _SnapPhysics(_SnapHolder());
  M3ECarouselController? _own;
  M3ECarouselController get _controller =>
      widget.controller ?? (_own ??= M3ECarouselController());

  CarouselStrategy? _strategy;

  @override
  void initState() {
    super.initState();
    _controller._carousel = this;
  }

  @override
  void didUpdateWidget(M3ECarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.controller ?? _own;
    if (!identical(old, _controller)) {
      if (identical(old?._carousel, this)) old?._carousel = null;
      _controller
        .._carousel = this
        .._current = old?._current ?? 0;
    }
  }

  @override
  void dispose() {
    if (identical(_controller._carousel, this)) _controller._carousel = null;
    _own?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final strategy = _strategy;
    if (strategy == null || !_scroll.hasClients) return;
    final now = strategy.itemNearest(
      _scroll.position.pixels,
      _controller._current,
    );
    if (now == _controller._current) return;
    _controller._setCurrent(now);
    widget.onItemChanged?.call(now);
  }

  Future<void> _scrollTo(int item, {required bool animated}) async {
    final strategy = _strategy;
    if (strategy == null || !_scroll.hasClients) return;
    final target = strategy.snaps[item.clamp(0, strategy.count - 1)];
    if (animated && !m3eReducedMotionOf(context)) {
      await _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 450),
        // Compose's spring, critically damped, of a stiffness of 400.
        curve: const _SnapCurve(),
      );
    } else {
      _scroll.jumpTo(target);
    }
  }

  CarouselStrategy? _strategyFor(double space) {
    final old = _strategy;
    final w = widget;
    final lines = switch (w._variant) {
      _Variant.multiBrowse => multiBrowseKeylines(
        space: space,
        spacing: w.itemSpacing,
        preferred: w.preferredItemWidth!,
        count: w.itemCount,
        minSmall: w.minSmallItemWidth,
        maxSmall: w.maxSmallItemWidth,
      ),
      _Variant.centeredHero => centeredHeroKeylines(
        space: space,
        spacing: w.itemSpacing,
        preferred: w.preferredItemWidth,
        count: w.itemCount,
        minSmall: w.minSmallItemWidth,
        maxSmall: w.maxSmallItemWidth,
      ),
      _Variant.uncontained => uncontainedKeylines(
        space: space,
        spacing: w.itemSpacing,
        size: w.preferredItemWidth!,
      ),
    };
    final next = CarouselStrategy.of(
      lines,
      space: space,
      spacing: w.itemSpacing,
      padding: w.contentPadding,
      count: w.itemCount,
    );
    // The same as before: the scrolling goes on.
    if (next != null &&
        old != null &&
        listEquals(next.snaps, old.snaps) &&
        next.itemSize == old.itemSize &&
        next.space == old.space &&
        next.spacing == old.spacing) {
      return old;
    }
    return next;
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: widget.semanticLabel,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final strategy = constraints.hasBoundedWidth
            ? _strategyFor(constraints.maxWidth)
            : null;
        assert(constraints.hasBoundedWidth, 'A carousel needs a width.');
        if (strategy == null) {
          _strategy = null;
          return const SizedBox.expand();
        }
        if (!identical(strategy, _strategy)) {
          _strategy = strategy;
          _physics.holder.snaps = widget._variant == _Variant.uncontained
              ? null
              : strategy.snaps;
          // Laid out anew, it stays with its item.
          final item = _controller._current.clamp(0, strategy.count - 1);
          _controller._current = item;
          if (_scroll.hasClients) {
            _scroll.position.correctPixels(strategy.snaps[item]);
          }
        }
        return Scrollable(
          axisDirection: switch (Directionality.of(context)) {
            TextDirection.ltr => AxisDirection.right,
            TextDirection.rtl => AxisDirection.left,
          },
          controller: _scroll,
          physics: _physics,
          viewportBuilder: (context, offset) => _Start(
            offset: offset,
            pixels: strategy.snaps[_controller._current],
            child: Viewport(
              axisDirection: switch (Directionality.of(context)) {
                TextDirection.ltr => AxisDirection.right,
                TextDirection.rtl => AxisDirection.left,
              },
              offset: offset,
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    width: strategy.length,
                    child: _Items(
                      strategy: strategy,
                      position: offset,
                      itemBuilder: widget.itemBuilder,
                      borderRadius: widget.itemBorderRadius,
                      onReveal: (item) => _scrollTo(item, animated: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Puts a new scroll position at [pixels] before it is first laid out.
class _Start extends StatefulWidget {
  const _Start({
    required this.offset,
    required this.pixels,
    required this.child,
  });

  final ViewportOffset offset;
  final double pixels;
  final Widget child;

  @override
  State<_Start> createState() => _StartState();
}

class _StartState extends State<_Start> {
  @override
  void initState() {
    super.initState();
    widget.offset.correctBy(widget.pixels - widget.offset.pixels);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The end of a drag as Compose's `singleAdvanceFlingBehavior` has it: to
/// the next item the way of the flick, or to the nearest, on a spring of a
/// stiffness of 400 without a bounce.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics(this.holder, {super.parent});

  final _SnapHolder holder;

  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 400,
  );

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) =>
      _SnapPhysics(holder, parent: buildParent(ancestor));

  @override
  bool get allowImplicitScrolling => false;

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final snaps = holder.snaps;
    if (snaps == null || position.outOfRange) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tolerance = toleranceFor(position);
    final pixels = position.pixels;
    double target;
    if (velocity > tolerance.velocity) {
      target = snaps.firstWhere(
        (snap) => snap > pixels + tolerance.distance,
        orElse: () => snaps.last,
      );
    } else if (velocity < -tolerance.velocity) {
      target = snaps.lastWhere(
        (snap) => snap < pixels - tolerance.distance,
        orElse: () => snaps.first,
      );
    } else {
      target = snaps.reduce(
        (a, b) => (b - pixels).abs() < (a - pixels).abs() ? b : a,
      );
    }
    if ((target - pixels).abs() < tolerance.distance) return null;
    return ScrollSpringSimulation(
      _spring,
      pixels,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// The places a carousel rests at now, for physics that its scroll position
/// keeps.
class _SnapHolder {
  List<double>? snaps;
}

/// Compose's snapping spring over the 450 ms it takes to settle.
class _SnapCurve extends Curve {
  const _SnapCurve();

  @override
  double transformInternal(double t) {
    final x = 20 * 0.45 * t;
    return 1 - (1 + x) * math.exp(-x);
  }
}

/// Builds the items near those in sight, and has them follow [position].
class _Items extends StatefulWidget {
  const _Items({
    required this.strategy,
    required this.position,
    required this.itemBuilder,
    required this.borderRadius,
    required this.onReveal,
  });

  final CarouselStrategy strategy;
  final ViewportOffset position;
  final M3ECarouselItemBuilder itemBuilder;
  final BorderRadius borderRadius;
  final ValueChanged<int> onReveal;

  @override
  State<_Items> createState() => _ItemsState();
}

class _ItemsState extends State<_Items> {
  late (int, int) _range = _rangeNow();

  /// Those whose full size, unmoved, is within two items of the carousel:
  /// Compose's pager keeps two beyond it.
  (int, int) _rangeNow() {
    final strategy = widget.strategy;
    final from = widget.position.pixels / strategy.pitch;
    final to = (widget.position.pixels + strategy.space) / strategy.pitch;
    final last = strategy.count - 1;
    return ((from.floor() - 2).clamp(0, last), (to.ceil() + 1).clamp(0, last));
  }

  @override
  void initState() {
    super.initState();
    widget.position.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(_Items oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.position, widget.position)) {
      oldWidget.position.removeListener(_onScroll);
      widget.position.addListener(_onScroll);
    }
    _range = _rangeNow();
  }

  @override
  void dispose() {
    widget.position.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final range = _rangeNow();
    if (range != _range) setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) => _ItemsLayout(
    strategy: widget.strategy,
    position: widget.position,
    first: _range.$1,
    borderRadius: widget.borderRadius,
    textDirection: Directionality.of(context),
    onReveal: widget.onReveal,
    children: [
      for (var index = _range.$1; index <= _range.$2; index++)
        IndexedSemantics(
          key: ValueKey(index),
          index: index,
          // Reached by the keyboard, an item comes to its place: in sight, but
          // narrow, it would not be scrolled to.
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (focused) {
              if (focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional) {
                widget.onReveal(index);
              }
            },
            child: RepaintBoundary(
              child: Builder(
                builder: (context) => widget.itemBuilder(
                  context,
                  index,
                  _ItemInfo(
                    widget.strategy,
                    widget.position,
                    index,
                    Directionality.of(context),
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _ItemInfo implements M3ECarouselItemInfo {
  const _ItemInfo(this._strategy, this._position, this._index, this._direction);

  final CarouselStrategy _strategy;
  final ViewportOffset _position;
  final int _index;
  final TextDirection _direction;

  @override
  void addListener(VoidCallback listener) => _position.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _position.removeListener(listener);

  @override
  double get size => _strategy.itemAt(_index, _position.pixels).size;

  @override
  double get minSize => _strategy.minItemSize;

  @override
  double get maxSize => _strategy.itemSize;

  @override
  double get shownFraction => maxSize > minSize
      ? clampDouble((size - minSize) / (maxSize - minSize), 0, 1)
      : 1;

  @override
  double get inset {
    final inset = (maxSize - size) / 2;
    return _direction == TextDirection.rtl ? -inset : inset;
  }
}

class _ItemsLayout extends MultiChildRenderObjectWidget {
  const _ItemsLayout({
    required this.strategy,
    required this.position,
    required this.first,
    required this.borderRadius,
    required this.textDirection,
    required this.onReveal,
    required super.children,
  });

  final CarouselStrategy strategy;
  final ViewportOffset position;

  /// The index of the first child.
  final int first;
  final BorderRadius borderRadius;
  final TextDirection textDirection;
  final ValueChanged<int> onReveal;

  @override
  _RenderItems createRenderObject(BuildContext context) => _RenderItems(
    strategy: strategy,
    position: position,
    first: first,
    borderRadius: borderRadius,
    textDirection: textDirection,
    onReveal: onReveal,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderItems renderObject) =>
      renderObject
        ..strategy = strategy
        ..position = position
        ..first = first
        ..borderRadius = borderRadius
        ..textDirection = textDirection
        ..onReveal = onReveal;
}

class _ItemParentData extends ContainerBoxParentData<RenderBox> {}

/// Lays every child out at an item's full size, once, and paints it masked
/// and moved to where the scrolling has it.
class _RenderItems extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ItemParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ItemParentData> {
  _RenderItems({
    required this._strategy,
    required this._position,
    required this._first,
    required this._borderRadius,
    required this._textDirection,
    required this.onReveal,
  });

  ValueChanged<int> onReveal;

  CarouselStrategy _strategy;
  set strategy(CarouselStrategy value) {
    if (identical(value, _strategy)) return;
    _strategy = value;
    markNeedsLayout();
  }

  ViewportOffset _position;
  set position(ViewportOffset value) {
    if (identical(value, _position)) return;
    if (attached) {
      _position.removeListener(_onScroll);
      value.addListener(_onScroll);
    }
    _position = value;
    _onScroll();
  }

  int _first;
  set first(int value) {
    if (value == _first) return;
    _first = value;
    _onScroll();
  }

  BorderRadius _borderRadius;
  set borderRadius(BorderRadius value) {
    if (value == _borderRadius) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    _onScroll();
  }

  void _onScroll() {
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ItemParentData) {
      child.parentData = _ItemParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position.addListener(_onScroll);
  }

  @override
  void detach() {
    _position.removeListener(_onScroll);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    size = constraints.biggest;
    final item = BoxConstraints.tightFor(
      width: _strategy.itemSize,
      height: size.height,
    );
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(item);
    }
  }

  /// The part of item [index] that shows, in this box.
  Rect _shown(int index) {
    final item = _strategy.itemAt(index, _position.pixels);
    final middle =
        index * _strategy.pitch + _strategy.itemSize / 2 + item.shift;
    return Rect.fromCenter(
      center: Offset(
        _textDirection == TextDirection.rtl ? size.width - middle : middle,
        size.height / 2,
      ),
      width: math.max(0, item.size),
      height: size.height,
    );
  }

  Offset _childOffset(Rect shown) =>
      Offset(shown.center.dx - _strategy.itemSize / 2, 0);

  void _forEach(void Function(RenderBox child, Rect shown) visit) {
    var index = _first;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      visit(child, _shown(index++));
    }
  }

  Rect _shownOf(RenderObject child) {
    var result = Rect.zero;
    _forEach((other, shown) {
      if (identical(other, child)) result = shown;
    });
    return result;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final from = _textDirection == TextDirection.rtl
        ? size.width - _position.pixels - _strategy.space
        : _position.pixels;
    final sight = Rect.fromLTWH(from, 0, _strategy.space, size.height);
    _forEach((child, shown) {
      if (shown.isEmpty || !shown.overlaps(sight)) return;
      context.pushClipRRect(
        needsCompositing,
        offset,
        shown,
        // Corners larger than the item are made to fit, as Compose's.
        _borderRadius.toRRect(shown),
        (context, offset) =>
            context.paintChild(child, offset + _childOffset(shown)),
      );
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var index = _first + childCount - 1;
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final shown = _shown(index--);
      if (!_borderRadius.toRRect(shown).contains(position)) continue;
      return result.addWithPaintOffset(
        offset: _childOffset(shown),
        position: position,
        hitTest: (result, transformed) =>
            child!.hitTest(result, position: transformed),
      );
    }
    return false;
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = _childOffset(_shownOf(child));
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }

  @override
  Rect? describeApproximatePaintClip(RenderObject child) => _shownOf(child);

  /// Something in an item is to show, as when it takes the focus: the
  /// carousel goes to the item, which then shows whole.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    RenderObject? at = descendant;
    while (at != null && !identical(at.parent, this)) {
      at = at.parent;
    }
    var index = _first;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (identical(child, at) &&
          _strategy.itemAt(index, _position.pixels).size <
              _strategy.itemSize - 1) {
        onReveal(index);
        break;
      }
      index++;
    }
    // And the page around it goes to the carousel.
    super.showOnScreen(duration: duration, curve: curve);
  }
}
