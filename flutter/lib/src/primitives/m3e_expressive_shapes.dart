import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'm3e_badge_pop.dart';
import 'm3e_primitives.dart';

/// Shared Material 3 Expressive sculptural shapes and organic visual primitives.
abstract final class M3EExpressiveShapes {
  /// Material's 12-sided cookie ([MaterialShapes.cookie12Sided]).
  static final ShapeBorder scallopedCookie = MaterialShapeBorder(
    shape: MaterialShapes.cookie12Sided,
  );

  /// Material's four-leaf clover ([MaterialShapes.clover4Leaf]).
  static final ShapeBorder clover = MaterialShapeBorder(
    shape: MaterialShapes.clover4Leaf,
  );

  /// A hexagon with soft corners ([M3ESoftPolygonBorder]).
  static const ShapeBorder softHexagon = M3ESoftPolygonBorder(sides: 6);

  /// A rectangle with its corners cut 18 logical pixels in: an octagon.
  static final ShapeBorder beveledOctagon = BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );

  /// A pill with a scalloped edge, as a stamp's
  /// ([M3EScallopedStampPillBorder]).
  static const ShapeBorder scallopedStamp = M3EScallopedStampPillBorder();

  /// A ticket with a notch in each side ([M3ETicketNotchBorder]).
  static const ShapeBorder ticketNotch = M3ETicketNotchBorder();

  /// A leaf: 28 logical pixels round at the top-left and bottom-right
  /// corners, 4 at the other two.
  static const ShapeBorder diagonalLeaf = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(28),
      bottomRight: Radius.circular(28),
      topRight: Radius.circular(4),
      bottomLeft: Radius.circular(4),
    ),
  );

  /// A rectangle with its corners cut 14 logical pixels in.
  static final ShapeBorder beveledTag = BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  /// An arch: 28 logical pixels round on top, 6 at the bottom.
  static const ShapeBorder flatBaseArch = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(28),
      topRight: Radius.circular(28),
      bottomLeft: Radius.circular(6),
      bottomRight: Radius.circular(6),
    ),
  );

  /// A [StadiumBorder]: fully round ends.
  static const ShapeBorder stadium = StadiumBorder();
}

/// Sculptural M3 Expressive badge supporting any [ShapeBorder], with the pop
/// of [M3EScallopedBadge] (the KMP kit's): when its tab of an
/// `M3ESpringTabStack` becomes the current one again, when [pulseKey]
/// changes, and when [shape] becomes another shape.
class M3EExpressiveBadge extends StatelessWidget {
  /// Creates a badge in [shape] around [child].
  const M3EExpressiveBadge({
    super.key,
    required this.size,
    required this.color,
    required this.shape,
    required this.child,
    this.pulseKey,
  });

  /// The badge's width and height, in logical pixels.
  final double size;

  /// The badge's fill.
  final Color color;

  /// The badge's outline, such as one of [M3EExpressiveShapes]; [child] is
  /// clipped to it.
  final ShapeBorder shape;

  /// Centred in the badge, inset by 0.16 of [size] on every side.
  final Widget child;

  /// When this changes to another non-null value, the badge plays its pop
  /// again (Flutter only).
  final Object? pulseKey;

  /// What counts as a change of shape: another Material shape (the cookie
  /// and the clover are both [MaterialShapeBorder]s), or any other border
  /// that is not equal to the old one.
  static Object _shapeKind(ShapeBorder shape) =>
      shape is MaterialShapeBorder ? shape.shape : shape;

  @override
  Widget build(BuildContext context) {
    return M3EBadgePop(
      pulseKey: pulseKey,
      shapeKey: _shapeKind(shape),
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: color,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: Center(
            child: Padding(padding: EdgeInsets.all(size * 0.16), child: child),
          ),
        ),
      ),
    );
  }
}

/// Clips a fill that grows from the start edge across [progress] of the
/// width, with a gentle vertical sine wave along its leading edge.
///
/// A clipper cannot read the ambient [Directionality]: pass
/// `Directionality.of(context)` as [textDirection] for the fill to grow from
/// the right in right-to-left layouts.
class M3EWaveFillClipper extends CustomClipper<Path> {
  /// Creates a clipper for a fill at [progress].
  const M3EWaveFillClipper({
    required this.progress,
    this.waveAmplitude = 6.0,
    this.waveCount = 2.0,
    this.textDirection = TextDirection.ltr,
  });

  /// How much of the width is filled, from 0 to 1.
  ///
  /// A value outside that range is clamped to it, and one that is not finite
  /// counts as 0. Nothing shows at 0.001 and below, and the whole area at
  /// 0.999 and above.
  final double progress;

  /// How far the wave swings to each side of the fill's edge, in logical
  /// pixels; less where the edge is closer than that to the side of the box.
  /// Defaults to 6.
  final double waveAmplitude;

  /// How many whole waves run down the edge. Defaults to 2.
  final double waveCount;

  /// Which side the fill grows from: the left for [TextDirection.ltr] (the
  /// default), the right for [TextDirection.rtl].
  final TextDirection textDirection;

  @override
  Path getClip(Size size) {
    final p = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    if (p <= 0.001) return Path();
    if (p >= 0.999) {
      return Path()..addRect(Offset.zero & size);
    }

    // Built from the left, then mirrored for right-to-left.
    final rtl = textDirection == TextDirection.rtl;
    double dx(double x) => rtl ? size.width - x : x;
    final baseX = size.width * p;
    final amp = math.min(waveAmplitude, math.min(baseX, size.width - baseX));
    const steps = 40;
    final path = Path()..moveTo(dx(0), 0);
    path.lineTo(dx(baseX), 0);
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = t * size.height;
      final x = baseX + amp * math.sin(t * math.pi * 2 * waveCount);
      path.lineTo(dx(x.clamp(0.0, size.width)), y);
    }
    path.lineTo(dx(0), size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant M3EWaveFillClipper oldClipper) {
    return oldClipper.progress != progress ||
        oldClipper.waveAmplitude != waveAmplitude ||
        oldClipper.waveCount != waveCount ||
        oldClipper.textDirection != textDirection;
  }
}

/// Clips a bottom-up rising fill container with a gentle horizontal sine wave
/// along its top surface (ideal for "savings jar" Bento cards).
class M3EBottomWaveFillClipper extends CustomClipper<Path> {
  /// Creates a clipper for a fill at [progress].
  const M3EBottomWaveFillClipper({
    required this.progress,
    this.waveAmplitude = 5.0,
    this.waveCount = 1.5,
  });

  /// How much of the height is filled, from 0 to 1.
  ///
  /// A value outside that range is clamped to it, and one that is not finite
  /// counts as 0. Nothing shows at 0.001 and below, and the whole area at
  /// 0.999 and above.
  final double progress;

  /// How far the wave swings above and below the fill's level, in logical
  /// pixels; less where the level is closer than that to the top or bottom.
  /// Defaults to 5.
  final double waveAmplitude;

  /// How many whole waves run across the top, left to right. Defaults to
  /// 1.5.
  final double waveCount;

  @override
  Path getClip(Size size) {
    final p = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    if (p <= 0.001) return Path();
    if (p >= 0.999) {
      return Path()..addRect(Offset.zero & size);
    }

    final baseY = size.height * (1.0 - p);
    final amp = math.min(waveAmplitude, math.min(baseY, size.height - baseY));
    const steps = 40;
    final path = Path()..moveTo(0, size.height);
    path.lineTo(0, baseY);
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      final y = baseY + amp * math.sin(t * math.pi * 2 * waveCount);
      path.lineTo(x, y.clamp(0.0, size.height));
    }
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant M3EBottomWaveFillClipper oldClipper) {
    return oldClipper.progress != progress ||
        oldClipper.waveAmplitude != waveAmplitude ||
        oldClipper.waveCount != waveCount;
  }
}

/// Vertical perforated tear-line painter for ticket-stub cards.
///
/// It is [strokeWidth] wide and as tall as its parent lets it be. Where the
/// parent leaves its height unbounded (in a [Column], say) it is 0 high and
/// draws nothing, as a [VerticalDivider] does. The dashes have round ends and
/// stop 6 logical pixels short of the top and the bottom.
class M3EDashedVerticalLine extends StatelessWidget {
  /// Creates a dashed vertical line in [color].
  const M3EDashedVerticalLine({
    super.key,
    required this.color,
    this.dashHeight = 4,
    this.dashGap = 4,
    this.strokeWidth = 1.2,
  }) : assert(dashHeight > 0),
       assert(dashGap >= 0);

  /// The dashes' color.
  final Color color;

  /// The length of each dash, in logical pixels. Defaults to 4.
  final double dashHeight;

  /// The space from one dash to the next, in logical pixels. Defaults to 4.
  final double dashGap;

  /// The line's thickness, in logical pixels. Defaults to 1.2.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    // LimitedBox: 0 high where the height is unbounded, as Container is.
    return LimitedBox(
      maxHeight: 0,
      child: CustomPaint(
        size: Size(strokeWidth, double.infinity),
        painter: _DashedLinePainter(
          color: color,
          dashHeight: dashHeight,
          dashGap: dashGap,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({
    required this.color,
    required this.dashHeight,
    required this.dashGap,
    required this.strokeWidth,
  });

  final Color color;
  final double dashHeight;
  final double dashGap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    // Dashes down an endless line would never end.
    if (!size.height.isFinite) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    var y = 6.0;
    final maxY = size.height - 6.0;
    final x = size.width / 2;
    while (y < maxY) {
      final endY = math.min(y + dashHeight, maxY);
      canvas.drawLine(Offset(x, y), Offset(x, endY), paint);
      y += dashHeight + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.dashHeight != dashHeight ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// A regular polygon with softly rounded corners and a vertex at the top,
/// drawn in a circle 0.96 of its rect's shorter side across, centred in it.
///
/// It draws no outline: it shapes fills and clips.
class M3ESoftPolygonBorder extends ShapeBorder {
  /// Creates a polygon with [sides] sides.
  const M3ESoftPolygonBorder({this.sides = 6});

  /// How many sides the polygon has. Defaults to 6.
  final int sides;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final radius = rect.shortestSide * 0.48;
    const cornerBlend = 0.24;
    final vertices = <Offset>[
      for (var i = 0; i < sides; i++)
        Offset(
          center.dx +
              radius * math.cos(-math.pi / 2 + (i * 2 * math.pi / sides)),
          center.dy +
              radius * math.sin(-math.pi / 2 + (i * 2 * math.pi / sides)),
        ),
    ];

    final path = Path();
    for (var i = 0; i < sides; i++) {
      final prev = vertices[(i - 1 + sides) % sides];
      final curr = vertices[i];
      final next = vertices[(i + 1) % sides];
      final start = Offset.lerp(curr, prev, cornerBlend)!;
      final end = Offset.lerp(curr, next, cornerBlend)!;
      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  // Equal values are the same shape, so that [M3EExpressiveBadge] does not
  // replay its pop when a rebuild hands it a new but equal border.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is M3ESoftPolygonBorder &&
        other.sides == sides;
  }

  @override
  int get hashCode => Object.hash(runtimeType, sides);
}

/// A rounded, squarish pill with a scalloped edge, as a postage stamp's.
///
/// The scallops swing 4 logical pixels in and out, and there are more of
/// them the wider the rect: one for about every 9 logical pixels, and at
/// least 10. It draws no outline: it shapes fills and clips.
class M3EScallopedStampPillBorder extends ShapeBorder {
  /// Creates a scalloped stamp shape.
  const M3EScallopedStampPillBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final rx = rect.width * 0.468;
    final ry = rect.height * 0.42;
    const amp = 4.0;
    final waves = math.max(10, (rect.width / 18).round() * 2);
    const steps = 180;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final wave = math.cos(waves * theta);
      final cosT = math.cos(theta);
      final sinT = math.sin(theta);
      final sx = cosT.sign * math.pow(cosT.abs(), 0.65).toDouble();
      final sy = sinT.sign * math.pow(sinT.abs(), 0.65).toDouble();
      final x = center.dx + rx * sx + amp * wave * cosT;
      final y = center.dy + ry * sy + amp * wave * sinT;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  // It has no fields: every instance is the same shape.
  @override
  bool operator ==(Object other) => other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;
}

/// A rounded rectangle with a half-round notch in the middle of its left and
/// right sides, as a ticket's.
///
/// A notch's radius is 0.14 of the rect's height, from 6 to 10 logical
/// pixels. It draws no outline: it shapes fills and clips.
class M3ETicketNotchBorder extends ShapeBorder {
  /// Creates a ticket shape with [cornerRadius] corners.
  const M3ETicketNotchBorder({this.cornerRadius = 18});

  /// The corners' radius, in logical pixels, at most 0.35 of the rect's
  /// shorter side. Defaults to 18.
  final double cornerRadius;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final cr = math.min(cornerRadius, rect.shortestSide * 0.35);
    final notchRadius = (rect.height * 0.14).clamp(6.0, 10.0);
    final midY = rect.center.dy;

    final path = Path()
      ..moveTo(rect.left + cr, rect.top)
      ..lineTo(rect.right - cr, rect.top)
      ..quadraticBezierTo(rect.right, rect.top, rect.right, rect.top + cr)
      ..lineTo(rect.right, midY - notchRadius)
      ..arcToPoint(
        Offset(rect.right, midY + notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(rect.right, rect.bottom - cr)
      ..quadraticBezierTo(rect.right, rect.bottom, rect.right - cr, rect.bottom)
      ..lineTo(rect.left + cr, rect.bottom)
      ..quadraticBezierTo(rect.left, rect.bottom, rect.left, rect.bottom - cr)
      ..lineTo(rect.left, midY + notchRadius)
      ..arcToPoint(
        Offset(rect.left, midY - notchRadius),
        radius: Radius.circular(notchRadius),
        clockwise: false,
      )
      ..lineTo(rect.left, rect.top + cr)
      ..quadraticBezierTo(rect.left, rect.top, rect.left + cr, rect.top)
      ..close();

    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other.runtimeType == runtimeType &&
        other is M3ETicketNotchBorder &&
        other.cornerRadius == cornerRadius;
  }

  @override
  int get hashCode => Object.hash(runtimeType, cornerRadius);
}
