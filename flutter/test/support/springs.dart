// Where the kit's spring animations are at a given time, for tests that
// check a component moves with its theme's springs.

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';

/// The expressive scheme, the one [M3ETheme.build] uses by default.
const M3EMotionScheme expressive = M3EMotionScheme.expressive;

/// How far [spring] has taken an animation that set off at rest, [elapsed]
/// in: 0 where it started, 1 at its target (above 1 while it overshoots).
double springProgress(SpringDescription spring, Duration elapsed) =>
    SpringSimulation(spring, 0, 1, 0).x(elapsed.inMicroseconds / 1e6);

/// [from] to [to], [spring]'s progress [elapsed] in.
double springValue(
  SpringDescription spring,
  Duration elapsed, {
  required double from,
  required double to,
}) => from + (to - from) * springProgress(spring, elapsed);

/// A scheme whose six springs are critically damped (no overshoot) and of
/// different speeds, so a component's progress at a given time shows which
/// of the six it moves with.
final M3EMotionScheme measured = M3EMotionScheme(
  fastEffects: _critical(36),
  fastSpatial: _critical(24),
  defaultEffects: _critical(16),
  defaultSpatial: _critical(11),
  slowEffects: _critical(7.5),
  slowSpatial: _critical(5),
);

SpringDescription _critical(double omega) =>
    SpringDescription.withDampingRatio(mass: 1, stiffness: omega * omega);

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
/// Only under-damped springs.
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
