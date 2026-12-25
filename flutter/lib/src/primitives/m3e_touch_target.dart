import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Reserves the minimum touch target around a smaller control, as Compose's
/// `Modifier.minimumInteractiveComponentSize()` does for its own components
/// (a chip's or a segmented button's `Surface(onClick)`, Surface.kt): the
/// child keeps its drawn size, centred in a box at least [minSize], and a
/// touch in the margin goes to the child. Not exported.
///
/// Flutter's own chips and buttons reserve the same box under
/// [MaterialTapTargetSize.padded] (see [minSizeOf]).
class M3ETouchTarget extends SingleChildRenderObjectWidget {
  /// Creates a box of at least [minSize] around [child].
  const M3ETouchTarget({super.key, required this.minSize, super.child});

  /// The box to reserve; [Size.zero] reserves none.
  final Size minSize;

  /// The theme's minimum touch target, as `ChoiceChip` and the buttons
  /// resolve it: 48x48dp (`kMinInteractiveDimension`), adjusted for the
  /// theme's visual density, under [MaterialTapTargetSize.padded] (the
  /// default on Android and iOS), and none under
  /// [MaterialTapTargetSize.shrinkWrap], as Compose's honours
  /// `LocalMinimumInteractiveComponentSize`.
  static Size minSizeOf(BuildContext context) {
    final theme = Theme.of(context);
    switch (theme.materialTapTargetSize) {
      case MaterialTapTargetSize.padded:
        final density = theme.visualDensity.baseSizeAdjustment;
        return Size(
          kMinInteractiveDimension + density.dx,
          kMinInteractiveDimension + density.dy,
        );
      case MaterialTapTargetSize.shrinkWrap:
        return Size.zero;
    }
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTouchTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTouchTarget).minSize = minSize;
  }
}

class _RenderTouchTarget extends RenderShiftedBox {
  _RenderTouchTarget(this._minSize) : super(null);

  Size get minSize => _minSize;
  Size _minSize;
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(child?.getMinIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(child?.getMaxIntrinsicWidth(height) ?? 0, minSize.width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(child?.getMinIntrinsicHeight(width) ?? 0, minSize.height);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(child?.getMaxIntrinsicHeight(width) ?? 0, minSize.height);

  Size _sizeFor(BoxConstraints constraints, Size childSize) =>
      constraints.constrain(
        Size(
          math.max(childSize.width, minSize.width),
          math.max(childSize.height, minSize.height),
        ),
      );

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(minSize);
    return _sizeFor(constraints, child.getDryLayout(constraints));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(minSize);
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTestChildren(result, position: position)) return true;
    final child = this.child;
    if (child == null) return false;
    // A touch in the margin goes to the child, at the same place along each
    // axis the child spans and at its middle along the other.
    final local = position - (child.parentData! as BoxParentData).offset;
    final inside = Offset(
      local.dx >= 0 && local.dx < child.size.width
          ? local.dx
          : child.size.width / 2,
      local.dy >= 0 && local.dy < child.size.height
          ? local.dy
          : child.size.height / 2,
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: position,
      hitTest: (result, _) => child.hitTest(result, position: inside),
    );
  }
}
