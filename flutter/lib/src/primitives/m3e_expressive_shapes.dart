import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import 'm3e_primitives.dart';

/// Shared Material 3 Expressive sculptural shapes and organic visual primitives.
abstract final class M3EExpressiveShapes {
  static const ShapeBorder scallopedCookie = M3EScallopedCookieBorder(
    petals: 12,
  );
  static const ShapeBorder clover = M3ECloverBorder();
  static const ShapeBorder softHexagon = M3ESoftPolygonBorder(sides: 6);
  static final ShapeBorder beveledOctagon = BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(18),
  );
  static const ShapeBorder scallopedStamp = M3EScallopedStampPillBorder();
  static const ShapeBorder ticketNotch = M3ETicketNotchBorder();
  static const ShapeBorder diagonalLeaf = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(28),
      bottomRight: Radius.circular(28),
      topRight: Radius.circular(4),
      bottomLeft: Radius.circular(4),
    ),
  );
  static final ShapeBorder beveledTag = BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  static const ShapeBorder flatBaseArch = RoundedRectangleBorder(
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(28),
      topRight: Radius.circular(28),
      bottomLeft: Radius.circular(6),
      bottomRight: Radius.circular(6),
    ),
  );
  static const ShapeBorder stadium = StadiumBorder();
}

/// Sculptural M3 Expressive badge supporting any [ShapeBorder] with a subtle
/// rotational settle animation when mounted or when [pulseKey] changes.
class M3EExpressiveBadge extends StatefulWidget {
  const M3EExpressiveBadge({
    super.key,
    required this.size,
    required this.color,
    required this.shape,
    required this.child,
    this.pulseKey,
  });

  final double size;
  final Color color;
  final ShapeBorder shape;
  final Widget child;
  final Object? pulseKey;

  @override
  State<M3EExpressiveBadge> createState() => _M3EExpressiveBadgeState();
}

class _M3EExpressiveBadgeState extends State<M3EExpressiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasPlayedEntrance = false;
  int? _lastActivationTick;
  double _baseAngle = 0.0;
  double _spinDelta = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: 1.0,
    );
  }

  void _triggerSpin({double radians = math.pi / 2}) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final currentProgress = M3EEasing.easeOutCubic.transform(_controller.value);
    _baseAngle = (_baseAngle + _spinDelta * currentProgress) % (math.pi * 2);
    _spinDelta = radians;
    _controller.forward(from: 0.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = M3ETabActivationScope.maybeTickOf(context);
    if (!_hasPlayedEntrance) {
      _hasPlayedEntrance = true;
      _lastActivationTick = tick;
      _triggerSpin();
      return;
    }
    if (tick != null && tick != _lastActivationTick) {
      _lastActivationTick = tick;
      _triggerSpin();
    }
  }

  @override
  void didUpdateWidget(covariant M3EExpressiveBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.pulseKey != null && widget.pulseKey != oldWidget.pulseKey) ||
        widget.shape.runtimeType != oldWidget.shape.runtimeType) {
      _triggerSpin(radians: math.pi / 3);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paddedChild = Padding(
      padding: EdgeInsets.all(widget.size * 0.16),
      child: widget.child,
    );

    if (MediaQuery.disableAnimationsOf(context)) {
      return SizedBox.square(
        dimension: widget.size,
        child: Material(
          color: widget.color,
          shape: widget.shape,
          clipBehavior: Clip.antiAlias,
          child: Center(child: paddedChild),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = M3EEasing.easeOutCubic.transform(_controller.value);
        final angle = _baseAngle + _spinDelta * t;
        return SizedBox.square(
          dimension: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: angle,
                child: SizedBox.square(
                  dimension: widget.size,
                  child: Material(
                    color: widget.color,
                    shape: widget.shape,
                    clipBehavior: Clip.antiAlias,
                  ),
                ),
              ),
              child!,
            ],
          ),
        );
      },
      child: paddedChild,
    );
  }
}

class M3EWaveFillClipper extends CustomClipper<Path> {
  const M3EWaveFillClipper({
    required this.progress,
    this.waveAmplitude = 6.0,
    this.waveCount = 2.0,
  });

  final double progress;
  final double waveAmplitude;
  final double waveCount;

  @override
  Path getClip(Size size) {
    final p = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    if (p <= 0.001) return Path();
    if (p >= 0.999) {
      return Path()..addRect(Offset.zero & size);
    }

    final baseX = size.width * p;
    final amp = math.min(waveAmplitude, math.min(baseX, size.width - baseX));
    const steps = 40;
    final path = Path()..moveTo(0, 0);
    path.lineTo(baseX, 0);
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final y = t * size.height;
      final x = baseX + amp * math.sin(t * math.pi * 2 * waveCount);
      path.lineTo(x.clamp(0.0, size.width), y);
    }
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant M3EWaveFillClipper oldClipper) {
    return oldClipper.progress != progress ||
        oldClipper.waveAmplitude != waveAmplitude ||
        oldClipper.waveCount != waveCount;
  }
}

/// Clips a bottom-up rising fill container with a gentle horizontal sine wave
/// along its top surface (ideal for "savings jar" Bento cards).
class M3EBottomWaveFillClipper extends CustomClipper<Path> {
  const M3EBottomWaveFillClipper({
    required this.progress,
    this.waveAmplitude = 5.0,
    this.waveCount = 1.5,
  });

  final double progress;
  final double waveAmplitude;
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
class M3EDashedVerticalLine extends StatelessWidget {
  const M3EDashedVerticalLine({
    super.key,
    required this.color,
    this.dashHeight = 4,
    this.dashGap = 4,
    this.strokeWidth = 1.2,
  });

  final Color color;
  final double dashHeight;
  final double dashGap;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(strokeWidth, double.infinity),
      painter: _DashedLinePainter(
        color: color,
        dashHeight: dashHeight,
        dashGap: dashGap,
        strokeWidth: strokeWidth,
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
        oldDelegate.dashGap != dashGap;
  }
}

class M3EScallopedCookieBorder extends ShapeBorder {
  const M3EScallopedCookieBorder({this.petals = 12});

  final int petals;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final rBase = rect.shortestSide * 0.435;
    final amp = rect.shortestSide * 0.062;
    const steps = 160;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final r = rBase + amp * math.cos(petals * theta);
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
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
}

class M3ECloverBorder extends ShapeBorder {
  const M3ECloverBorder();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final center = rect.center;
    final rBase = rect.shortestSide * 0.405;
    final amp = rect.shortestSide * 0.092;
    const steps = 160;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final r = rBase + amp * math.cos(4 * (theta - math.pi / 4));
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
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
}

class M3ESoftPolygonBorder extends ShapeBorder {
  const M3ESoftPolygonBorder({this.sides = 6});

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
}

class M3EScallopedStampPillBorder extends ShapeBorder {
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
}

class M3ETicketNotchBorder extends ShapeBorder {
  const M3ETicketNotchBorder({this.cornerRadius = 18});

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
}
