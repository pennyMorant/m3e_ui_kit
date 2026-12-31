// Where the kit's spring animations are at a given time, for tests that
// check a component moves with its theme's springs.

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
