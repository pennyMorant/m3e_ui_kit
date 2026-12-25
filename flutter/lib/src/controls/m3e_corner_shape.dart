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
 * Modified for m3e_ui_kit: a Dart port of the corner-based shapes the
 * toggle buttons, button groups and split buttons of
 * androidx.compose.material3 1.5.0 morph between (ToggleButton.kt,
 * ButtonGroup.kt, SplitButton.kt and internal/AnimatedShape.kt):
 * androidx.compose.foundation's CornerSize, RoundedCornerShape and its
 * lerp, and CornerBasedShape.createOutline's corner scaling, as a Flutter
 * OutlinedBorder.
 */

import 'dart:math' as math;
import 'dart:ui' as ui show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The size of one corner of an [M3ERoundedCornerShape]: Compose's
/// `CornerSize`.
///
/// A corner is either a fixed size in logical pixels ([M3ECornerSize.dp]) or
/// a percentage of the shape's shorter side ([M3ECornerSize.percent]), which
/// is what makes Compose's `CircleShape` a pill on any rectangle:
/// [M3ECornerSize.full] is 50%.
@immutable
abstract class M3ECornerSize {
  const M3ECornerSize._();

  /// A corner of [dp] logical pixels: Compose's `CornerSize(Dp)`.
  const factory M3ECornerSize.dp(double dp) = _DpCornerSize;

  /// A corner of [percent] percent of the shape's shorter side: Compose's
  /// `CornerSize(percent)`. [percent] is between 0 and 100.
  const factory M3ECornerSize.percent(double percent) = _PercentCornerSize;

  /// A square corner.
  static const M3ECornerSize zero = M3ECornerSize.dp(0);

  /// A fully round corner, half the shape's shorter side: the corners of
  /// Compose's `CircleShape` (`CornerSize(50)`). Compose's
  /// `ShapeDefaults.CornerFull` is `CornerSize(100)`, which the shape scales
  /// down to the same round end at rest, but which a shape morph blends
  /// from its full size.
  static const M3ECornerSize full = M3ECornerSize.percent(50);

  /// The corner's radius in logical pixels on a shape of [shapeSize]. Never
  /// negative.
  double toPx(Size shapeSize);

  /// This corner scaled by [t], as [ShapeBorder.scale] scales a border:
  /// fixed corners scale, percentages keep their proportion.
  M3ECornerSize scale(double t);

  /// Interpolates between [a] and [b] as Compose's `RoundedCornerShape`
  /// lerp does: each corner resolves to logical pixels on the shape's size
  /// and those lerp, so a fully round corner and a fixed one morph
  /// smoothly. [t] is not clamped, so a spring's overshoot carries through.
  static M3ECornerSize lerp(M3ECornerSize a, M3ECornerSize b, double t) {
    if (t == 0 || a == b) return a;
    if (t == 1) return b;
    if (a is _DpCornerSize && b is _DpCornerSize) {
      return M3ECornerSize.dp(ui.lerpDouble(a.dp, b.dp, t)!);
    }
    if (a is _PercentCornerSize && b is _PercentCornerSize) {
      return M3ECornerSize.percent(ui.lerpDouble(a.percent, b.percent, t)!);
    }
    return _LerpCornerSize(a, b, t);
  }
}

class _DpCornerSize extends M3ECornerSize {
  const _DpCornerSize(this.dp) : super._();

  final double dp;

  @override
  double toPx(Size shapeSize) => math.max(dp, 0);

  @override
  M3ECornerSize scale(double t) => _DpCornerSize(dp * t);

  @override
  bool operator ==(Object other) => other is _DpCornerSize && other.dp == dp;

  @override
  int get hashCode => dp.hashCode;

  @override
  String toString() => 'M3ECornerSize.dp(${dp.toStringAsFixed(1)})';
}

class _PercentCornerSize extends M3ECornerSize {
  const _PercentCornerSize(this.percent) : super._();

  final double percent;

  @override
  double toPx(Size shapeSize) =>
      math.max(shapeSize.shortestSide * percent / 100, 0);

  @override
  M3ECornerSize scale(double t) => this;

  @override
  bool operator ==(Object other) =>
      other is _PercentCornerSize && other.percent == percent;

  @override
  int get hashCode => percent.hashCode;

  @override
  String toString() => 'M3ECornerSize.percent(${percent.toStringAsFixed(1)})';
}

/// Compose's lerp of two corner sizes of different kinds: resolved on the
/// shape's size, then interpolated.
class _LerpCornerSize extends M3ECornerSize {
  const _LerpCornerSize(this.a, this.b, this.t) : super._();

  final M3ECornerSize a;
  final M3ECornerSize b;
  final double t;

  @override
  double toPx(Size shapeSize) =>
      math.max(ui.lerpDouble(a.toPx(shapeSize), b.toPx(shapeSize), t)!, 0);

  @override
  M3ECornerSize scale(double factor) =>
      _LerpCornerSize(a.scale(factor), b.scale(factor), t);

  @override
  String toString() => 'M3ECornerSize.lerp($a, $b, ${t.toStringAsFixed(2)})';
}

/// A rectangle with rounded corners whose sizes are [M3ECornerSize]s:
/// Compose's `RoundedCornerShape`, as a Flutter [OutlinedBorder].
///
/// The corners are named by reading direction, as Compose's are: in a
/// right-to-left layout [topStart] is the top right corner. Fixed corners
/// and percentages of the shorter side mix, so one shape can be fully
/// round at its start and 8dp round at its end, as the leading button of a
/// connected button group is. Where two corners on the start side (or on
/// the end side) add up to more than the shorter side, both shrink by the
/// same factor, as Compose's `CornerBasedShape` does.
///
/// Two of these lerp corner by corner in logical pixels, which is how
/// `M3EToggleButton` morphs between its shapes.
class M3ERoundedCornerShape extends OutlinedBorder {
  /// Creates a shape with the given corners and border [side].
  const M3ERoundedCornerShape({
    this.topStart = M3ECornerSize.zero,
    this.topEnd = M3ECornerSize.zero,
    this.bottomEnd = M3ECornerSize.zero,
    this.bottomStart = M3ECornerSize.zero,
    super.side,
  });

  /// Creates a shape whose four corners are [size].
  const M3ERoundedCornerShape.all(M3ECornerSize size, {super.side})
    : topStart = size,
      topEnd = size,
      bottomEnd = size,
      bottomStart = size;

  /// Creates a shape whose four corners are [radius] logical pixels.
  M3ERoundedCornerShape.circular(
    double radius, {
    BorderSide side = BorderSide.none,
  }) : this.all(M3ECornerSize.dp(radius), side: side);

  /// A pill: every corner is half the shorter side. Compose's `CircleShape`
  /// (`ShapeTokens.CornerFull`), which on a rectangle is a stadium.
  static const M3ERoundedCornerShape full = M3ERoundedCornerShape.all(
    M3ECornerSize.full,
  );

  /// The top corner at the start of the reading direction.
  final M3ECornerSize topStart;

  /// The top corner at the end of the reading direction.
  final M3ECornerSize topEnd;

  /// The bottom corner at the end of the reading direction.
  final M3ECornerSize bottomEnd;

  /// The bottom corner at the start of the reading direction.
  final M3ECornerSize bottomStart;

  /// The corner radii, in logical pixels, of this shape drawn in [rect] for
  /// [textDirection] (left to right when null): Compose's
  /// `CornerBasedShape.createOutline`, which shrinks the start pair or the
  /// end pair of corners when they add up to more than the shorter side.
  BorderRadius resolveRadii(Rect rect, [TextDirection? textDirection]) {
    final size = rect.size;
    var ts = topStart.toPx(size);
    var te = topEnd.toPx(size);
    var be = bottomEnd.toPx(size);
    var bs = bottomStart.toPx(size);
    final minDimension = size.shortestSide;
    if (ts + bs > minDimension) {
      final scale = minDimension / (ts + bs);
      ts *= scale;
      bs *= scale;
    }
    if (te + be > minDimension) {
      final scale = minDimension / (te + be);
      te *= scale;
      be *= scale;
    }
    final rtl = textDirection == TextDirection.rtl;
    return BorderRadius.only(
      topLeft: Radius.circular(rtl ? te : ts),
      topRight: Radius.circular(rtl ? ts : te),
      bottomRight: Radius.circular(rtl ? bs : be),
      bottomLeft: Radius.circular(rtl ? be : bs),
    );
  }

  RRect _rrect(Rect rect, TextDirection? textDirection) =>
      resolveRadii(rect, textDirection).toRRect(rect);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  M3ERoundedCornerShape scale(double t) => M3ERoundedCornerShape(
    topStart: topStart.scale(t),
    topEnd: topEnd.scale(t),
    bottomEnd: bottomEnd.scale(t),
    bottomStart: bottomStart.scale(t),
    side: side.scale(t),
  );

  @override
  M3ERoundedCornerShape copyWith({
    BorderSide? side,
    M3ECornerSize? topStart,
    M3ECornerSize? topEnd,
    M3ECornerSize? bottomEnd,
    M3ECornerSize? bottomStart,
  }) => M3ERoundedCornerShape(
    topStart: topStart ?? this.topStart,
    topEnd: topEnd ?? this.topEnd,
    bottomEnd: bottomEnd ?? this.bottomEnd,
    bottomStart: bottomStart ?? this.bottomStart,
    side: side ?? this.side,
  );

  /// Interpolates [a] to [b] corner by corner with [M3ECornerSize.lerp], and
  /// their sides with [BorderSide.lerp]. [t] is not clamped.
  static M3ERoundedCornerShape lerpShapes(
    M3ERoundedCornerShape a,
    M3ERoundedCornerShape b,
    double t,
  ) {
    if (t == 0) return a;
    if (t == 1) return b;
    return M3ERoundedCornerShape(
      topStart: M3ECornerSize.lerp(a.topStart, b.topStart, t),
      topEnd: M3ECornerSize.lerp(a.topEnd, b.topEnd, t),
      bottomEnd: M3ECornerSize.lerp(a.bottomEnd, b.bottomEnd, t),
      bottomStart: M3ECornerSize.lerp(a.bottomStart, b.bottomStart, t),
      side: BorderSide.lerp(a.side, b.side, clampDouble(t, 0, 1)),
    );
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is M3ERoundedCornerShape) return lerpShapes(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is M3ERoundedCornerShape) return lerpShapes(this, b, t);
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect, textDirection).deflate(side.strokeInset));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect, textDirection));

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) {
    canvas.drawRRect(_rrect(rect, textDirection), paint);
  }

  @override
  bool get preferPaintInterior => true;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    switch (side.style) {
      case BorderStyle.none:
        break;
      case BorderStyle.solid:
        final borderRect = _rrect(rect, textDirection);
        if (side.width == 0) {
          canvas.drawRRect(borderRect, side.toPaint());
        } else {
          canvas.drawDRRect(
            borderRect.inflate(side.strokeOutset),
            borderRect.deflate(side.strokeInset),
            Paint()..color = side.color,
          );
        }
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is M3ERoundedCornerShape &&
        other.topStart == topStart &&
        other.topEnd == topEnd &&
        other.bottomEnd == bottomEnd &&
        other.bottomStart == bottomStart &&
        other.side == side;
  }

  @override
  int get hashCode =>
      Object.hash(topStart, topEnd, bottomEnd, bottomStart, side);

  @override
  String toString() =>
      'M3ERoundedCornerShape($topStart, $topEnd, $bottomEnd, $bottomStart, '
      '$side)';
}

/// [shape] as an [M3ERoundedCornerShape], when it is one of the shapes
/// Compose's buttons morph between (`CornerBasedShape`s): one already, a
/// [StadiumBorder] (Compose's `CircleShape`), or a [RoundedRectangleBorder]
/// with circular corners, read in [textDirection].
///
/// Null for any other shape, elliptical corners included: a button switches
/// to those at once, as Compose's do to shapes that are not corner-based.
/// Not exported: the buttons' own helper.
M3ERoundedCornerShape? cornerShapeOf(
  ShapeBorder? shape,
  TextDirection textDirection,
) {
  switch (shape) {
    case M3ERoundedCornerShape():
      return shape;
    case StadiumBorder(:final side):
      return M3ERoundedCornerShape.full.copyWith(side: side);
    case RoundedRectangleBorder(:final borderRadius, :final side):
      final radii = borderRadius.resolve(textDirection);
      M3ECornerSize? corner(Radius radius) =>
          radius.x == radius.y ? M3ECornerSize.dp(radius.x) : null;
      final rtl = textDirection == TextDirection.rtl;
      final topStart = corner(rtl ? radii.topRight : radii.topLeft);
      final topEnd = corner(rtl ? radii.topLeft : radii.topRight);
      final bottomEnd = corner(rtl ? radii.bottomLeft : radii.bottomRight);
      final bottomStart = corner(rtl ? radii.bottomRight : radii.bottomLeft);
      if (topStart == null ||
          topEnd == null ||
          bottomEnd == null ||
          bottomStart == null) {
        return null;
      }
      return M3ERoundedCornerShape(
        topStart: topStart,
        topEnd: topEnd,
        bottomEnd: bottomEnd,
        bottomStart: bottomStart,
        side: side,
      );
    default:
      return null;
  }
}
