import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import 'm3e_primitives.dart' show M3ETabActivationScope;

/// The pop the KMP kit's `M3EScallopedBadge` plays (M3EShapes.kt), for the
/// Flutter kit's badges. Not exported: `M3EScallopedBadge` and
/// `M3EExpressiveBadge` wrap themselves in it.
///
/// KMP runs, in a `LaunchedEffect(activationTick)` (so when the badge enters
/// composition, and whenever the tick of its tab changes), if the tick is
/// above 0 and reduced motion is off:
///
/// ```kotlin
/// scale.snapTo(0.86f)
/// rotation.snapTo(-10f)
/// scale.animateTo(1f, spring(dampingRatio = 0.52f, stiffness = 360f))
/// rotation.animateTo(0f, spring(dampingRatio = 0.65f, stiffness = 320f))
/// ```
///
/// and draws the whole badge, shape and icon, through
/// `graphicsLayer { scaleX; scaleY; rotationZ }` about its centre. The two
/// `animateTo` calls suspend one after the other, so the badge keeps its 10°
/// counter-clockwise tilt while it scales up, and turns upright only once the
/// scale spring has ended.
///
/// Outside a tab stack, and in the tab that shows first, the tick is 0: the
/// badge does not pop. [pulseKey] and [shapeKey] replay the same pop; in the
/// KMP kit, `M3EExpressiveBadge` replays it for both too, and
/// `M3EScallopedBadge` for neither.
class M3EBadgePop extends StatefulWidget {
  /// Creates a pop around [child].
  const M3EBadgePop({
    super.key,
    required this.child,
    this.pulseKey,
    this.shapeKey,
  });

  /// The widget that scales and turns, about its centre.
  final Widget child;

  /// Replays the pop when it changes to another non-null value.
  final Object? pulseKey;

  /// Replays the pop when it changes.
  final Object? shapeKey;

  /// The scale the pop starts from.
  static const double fromScale = 0.86;

  /// The tilt the pop starts from, in degrees; negative is counter-clockwise,
  /// as in Compose's `rotationZ` and Flutter's [Transform.rotate].
  static const double fromDegrees = -10;

  /// KMP's `spring(dampingRatio = 0.52f, stiffness = 360f)` for the scale.
  static final SpringDescription scaleSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 360, ratio: 0.52);

  /// KMP's `spring(dampingRatio = 0.65f, stiffness = 320f)` for the turn.
  static final SpringDescription turnSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 320, ratio: 0.65);

  /// When Compose ends the scale spring: 283 ms.
  static final Duration scaleDuration = composeSpringDuration(
    dampingRatio: 0.52,
    stiffness: 360,
    displacement: fromScale - 1,
  );

  /// When Compose ends the turn spring, counted from the end of the scale
  /// spring: 617 ms.
  static final Duration turnDuration = composeSpringDuration(
    dampingRatio: 0.65,
    stiffness: 320,
    displacement: fromDegrees,
  );

  /// The scale and the tilt (in degrees) [elapsed] into the pop.
  static ({double scale, double degrees}) valuesAt(Duration elapsed) {
    double seconds(Duration d) =>
        d.inMicroseconds / Duration.microsecondsPerSecond;
    if (elapsed < scaleDuration) {
      return (
        scale: SpringSimulation(
          scaleSpring,
          fromScale,
          1,
          0,
        ).x(seconds(elapsed)),
        degrees: fromDegrees,
      );
    }
    final turning = elapsed - scaleDuration;
    if (turning < turnDuration) {
      return (
        scale: 1,
        degrees: SpringSimulation(
          turnSpring,
          fromDegrees,
          0,
          0,
        ).x(seconds(turning)),
      );
    }
    return (scale: 1, degrees: 0);
  }

  @override
  State<M3EBadgePop> createState() => _M3EBadgePopState();
}

// Ported from androidx.compose.animation.core SpringEstimation.kt
// (`estimateUnderDamped`), Copyright 2020 The Android Open Source Project,
// licensed under the Apache License, Version 2.0.

/// How long Compose runs a spring that starts at rest [displacement] away
/// from its target: until its envelope stays within the visibility threshold
/// (`Spring.DefaultDisplacementThreshold`, 0.01, which a `spring()` without
/// one uses), in whole milliseconds, as Compose 1.13's
/// `FloatSpringSpec.getDurationNanos` takes it from
/// `estimateAnimationDurationMillis` (animation-core SpringEstimation.kt,
/// `estimateUnderDamped`). At that time Compose snaps to the target.
///
/// Only under-damped springs, the only ones the pop uses.
Duration composeSpringDuration({
  required double dampingRatio,
  required double stiffness,
  required double displacement,
  double visibilityThreshold = 0.01,
}) {
  assert(dampingRatio > 0 && dampingRatio < 1);
  final p0 = (displacement / visibilityThreshold).abs();
  if (p0 == 0) return Duration.zero;
  final r = -dampingRatio * math.sqrt(stiffness);
  final dampedFrequency =
      math.sqrt(stiffness) * math.sqrt(1 - dampingRatio * dampingRatio);
  final c2 = -r * p0 / dampedFrequency;
  final c = math.sqrt(p0 * p0 + c2 * c2);
  return Duration(milliseconds: (math.log(1 / c) / r * 1000).floor());
}

class _M3EBadgePopState extends State<M3EBadgePop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: M3EBadgePop.scaleDuration + M3EBadgePop.turnDuration,
    value: 1,
  );
  int? _tick;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = M3ETabActivationScope.maybeTickOf(context) ?? 0;
    if (tick != _tick) {
      _tick = tick;
      if (tick > 0) _pop();
    }
  }

  @override
  void didUpdateWidget(covariant M3EBadgePop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.pulseKey != null && widget.pulseKey != oldWidget.pulseKey) ||
        widget.shapeKey != oldWidget.shapeKey) {
      _pop();
    }
  }

  void _pop() {
    if (m3eReducedMotionOf(context)) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final values = M3EBadgePop.valuesAt(
          _controller.duration! * _controller.value,
        );
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.rotationZ(values.degrees * math.pi / 180)
            ..scaleByDouble(values.scale, values.scale, 1, 1),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
