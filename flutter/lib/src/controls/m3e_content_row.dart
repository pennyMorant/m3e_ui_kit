import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A button's content laid out as Compose lays out a `Row` of unweighted
/// children with `Arrangement.Center` and `Alignment.CenterVertically`:
/// each child, in order, gets the width the ones before it left, and the
/// row is centred in the width it is given.
///
/// So content too wide for its button (one squeezed by a button group, or
/// given a fixed width) shrinks from its end — a fixed-size icon slot is
/// cut to what is left, the label after it to nothing — and is clipped by
/// the button, as in Compose; a Flutter [Row] would report an overflow.
class M3EContentRow extends MultiChildRenderObjectWidget {
  /// Lays out [children] in a row.
  const M3EContentRow({super.key, super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderContentRow(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderContentRow).textDirection = Directionality.of(
      context,
    );
  }
}

class _ContentRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderContentRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ContentRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ContentRowParentData> {
  _RenderContentRow(this._textDirection);

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ContentRowParentData) {
      child.parentData = _ContentRowParentData();
    }
  }

  Iterable<RenderBox> get _children sync* {
    var child = firstChild;
    while (child != null) {
      yield child;
      child = childAfter(child);
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
    0.0,
    (sum, child) => sum + child.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _children.fold(
    0.0,
    (sum, child) => sum + child.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      _measure(BoxConstraints(maxWidth: width), _dryLayout).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  static Size _dryLayout(RenderBox child, BoxConstraints constraints) =>
      child.getDryLayout(constraints);

  static Size _layout(RenderBox child, BoxConstraints constraints) {
    child.layout(constraints, parentUsesSize: true);
    return child.size;
  }

  /// Compose's `RowColumnMeasurePolicy` for unweighted children: each gets
  /// the main axis the ones before it left, and the cross axis loosely.
  ({Size size, List<Size> children}) _measure(
    BoxConstraints constraints,
    Size Function(RenderBox, BoxConstraints) layoutChild,
  ) {
    final sizes = <Size>[];
    var used = 0.0;
    var height = 0.0;
    for (final child in _children) {
      final size = layoutChild(
        child,
        BoxConstraints(
          maxWidth: math.max(0, constraints.maxWidth - used),
          maxHeight: constraints.maxHeight,
        ),
      );
      sizes.add(size);
      used += size.width;
      height = math.max(height, size.height);
    }
    return (size: constraints.constrain(Size(used, height)), children: sizes);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, _dryLayout).size;

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final measured = _measure(constraints, _dryLayout);
    final offsets = _offsets(measured.size, measured.children);
    double? result;
    var i = 0;
    for (final child in _children) {
      final childBaseline = child.getDryBaseline(
        BoxConstraints(
          maxWidth: measured.children[i].width,
          maxHeight: constraints.maxHeight,
        ),
        baseline,
      );
      if (childBaseline != null) {
        final candidate = offsets[i].dy + childBaseline;
        result = result == null ? candidate : math.min(result, candidate);
      }
      i++;
    }
    return result;
  }

  /// Centred on both axes, from the start of the reading direction.
  List<Offset> _offsets(Size size, List<Size> children) {
    final used = children.fold(0.0, (sum, child) => sum + child.width);
    var x = (size.width - used) / 2;
    final offsets = <Offset>[];
    for (final child in children) {
      final dx = _textDirection == TextDirection.ltr
          ? x
          : size.width - x - child.width;
      offsets.add(Offset(dx, (size.height - child.height) / 2));
      x += child.width;
    }
    return offsets;
  }

  @override
  void performLayout() {
    final measured = _measure(constraints, _layout);
    size = measured.size;
    final offsets = _offsets(size, measured.children);
    var i = 0;
    for (final child in _children) {
      (child.parentData! as _ContentRowParentData).offset = offsets[i++];
    }
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
