import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';

/// Hero ring progress, as the KMP kit's `M3EAnimatedRingProgress`: a
/// determinate ring [size] wide with a [strokeWidth] stroke, drawn as
/// Compose's `CircularProgressIndicator` draws it (the KMP kit uses that
/// one), with [child] in the middle.
///
/// The ring starts at 12 o'clock and fills clockwise, in a right-to-left
/// layout too, with round ends, and leaves Compose's 4dp track gap on each
/// side of the part done. Compose measures that gap along a circle as wide
/// as the ring and counts the round ends into it, so at the default
/// 26-pixel stroke the ends of the track meet those of the part done.
/// Flutter's [CircularProgressIndicator] measures it along the middle of the
/// stroke and keeps it whole at small values, where Compose shrinks it;
/// hence its own painter.
///
/// Changes in [value] animate with the spring Compose recommends for
/// progress (`ProgressIndicatorDefaults.ProgressAnimationSpec`), as
/// `M3EGappedLinearProgress` does, or jump when the platform asks for
/// reduced motion. The animation repaints only the ring. Colors default to
/// Compose's: primary and secondaryContainer.
///
/// Screen readers read the ring as a progress bar at [value], as a
/// percentage; [child] is read on its own.
class M3EAnimatedRingProgress extends StatefulWidget {
  /// Creates a ring at [value].
  const M3EAnimatedRingProgress({
    super.key,
    required this.value,
    this.size = 158,
    this.strokeWidth = 26,
    this.activeColor,
    this.trackColor,
    this.child,
  });

  /// The progress, from 0 to 1, as KMP's `progress`.
  ///
  /// A value outside that range is clamped to it, as the KMP kit's (infinity
  /// to 1, as a share over a budget of 0), and NaN shows as 0.
  final double value;

  /// The ring's diameter, in logical pixels. Defaults to 158.
  final double size;

  /// The ring's thickness, in logical pixels. Defaults to 26.
  final double strokeWidth;

  /// The color of the arc done; the scheme's primary when null.
  final Color? activeColor;

  /// The color of the arc left; the scheme's secondaryContainer when null.
  final Color? trackColor;

  /// Content in the middle of the ring, such as the percentage, as KMP's
  /// `centerContent`. It may be as large as the ring and is centred in it.
  final Widget? child;

  @override
  State<M3EAnimatedRingProgress> createState() =>
      _M3EAnimatedRingProgressState();
}

/// Compose's `ProgressIndicatorDefaults.ProgressAnimationSpec`: no bounce,
/// `Spring.StiffnessVeryLow`, settling within 0.1% of the range. The same as
/// `M3EGappedLinearProgress`'s.
final SpringDescription _progressSpring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 50,
  ratio: 1,
);
const Tolerance _progressTolerance = Tolerance(distance: 0.001);

class _M3EAnimatedRingProgressState extends State<M3EAnimatedRingProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
    value: _target(widget.value),
  );

  static double _target(double value) =>
      value.isNaN ? 0.0 : value.clamp(0.0, 1.0);

  @override
  void didUpdateWidget(covariant M3EAnimatedRingProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _target(widget.value);
    if (target == _target(oldWidget.value)) return;
    if (m3eReducedMotionOf(context)) {
      _progress.value = target;
      return;
    }
    _progress.animateWith(
      SpringSimulation(
        _progressSpring,
        _progress.value,
        target,
        _progress.velocity,
        tolerance: _progressTolerance,
        // Compose sets the target once the spring is within its threshold.
        snapToEnd: true,
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = _target(widget.value);
    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            // A node of its own, as Compose's indicator merges only itself;
            // the child beside it is read separately.
            child: Semantics(
              container: true,
              role: SemanticsRole.progressBar,
              minValue: '0',
              maxValue: '100',
              value: '${(target * 100).round()}%',
              // The ring redraws on every frame of the animation; the rest
              // of the page does not.
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _RingProgressPainter(
                    progress: _progress,
                    color: widget.activeColor ?? scheme.primary,
                    trackColor: widget.trackColor ?? scheme.secondaryContainer,
                    strokeWidth: widget.strokeWidth,
                  ),
                ),
              ),
            ),
          ),
          ?widget.child,
        ],
      ),
    );
  }
}

// Ported from androidx.compose.material3 ProgressIndicator.kt (the
// determinate `CircularProgressIndicator` and `drawCircularIndicator`),
// Copyright 2022 The Android Open Source Project, licensed under the Apache
// License, Version 2.0.

/// Compose's determinate `CircularProgressIndicator` drawing, with its
/// defaults: `StrokeCap.Round` and a 4dp track gap
/// (`CircularIndicatorTrackGapSize`).
class _RingProgressPainter extends CustomPainter {
  _RingProgressPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  /// Compose's `CircularIndicatorTrackGapSize`.
  static const double _gap = 4;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final value = progress.value;
    final current = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    // In degrees from 3 o'clock, clockwise, as Compose's: from 12 o'clock.
    const startAngle = 270.0;
    final sweep = current * 360;
    // The round caps reach half the stroke into the gap from each side, so
    // the gap grows by the stroke width. Compose measures it along a circle
    // as wide as the indicator, not along the stroke's middle.
    final adjustedGap = size.height > size.width ? _gap : _gap + strokeWidth;
    final gapSweep = adjustedGap / (math.pi * size.width) * 360;
    final trackGap = math.min(sweep, gapSweep);
    _drawArc(
      canvas,
      size,
      startAngle + sweep + trackGap,
      360 - sweep - trackGap * 2,
      trackColor,
    );
    _drawArc(canvas, size, startAngle, sweep, color);
  }

  /// Compose's `drawCircularIndicator`: an arc of [sweep] degrees from
  /// [start] along the middle of the stroke, which is as wide as the canvas.
  void _drawArc(
    Canvas canvas,
    Size size,
    double start,
    double sweep,
    Color color,
  ) {
    // As Android's Canvas.drawArc (Skia): no sweep, nothing drawn, not even
    // the round caps.
    if (sweep == 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final inset = strokeWidth / 2;
    final diameter = size.width - strokeWidth;
    if (sweep.abs() >= 360) {
      canvas.drawCircle(
        Offset(inset + diameter / 2, inset + diameter / 2),
        diameter / 2,
        paint,
      );
      return;
    }
    // A negative sweep (the track, when the part done leaves less than the
    // two gaps) runs back from [start], as Android draws it.
    if (sweep < 0) {
      start += sweep;
      sweep = -sweep;
    }
    canvas.drawArc(
      Rect.fromLTWH(inset, inset, diameter, diameter),
      start * math.pi / 180,
      sweep * math.pi / 180,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingProgressPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      strokeWidth != oldDelegate.strokeWidth;
}
