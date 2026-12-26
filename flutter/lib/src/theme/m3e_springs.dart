import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// Compose's `Spring.DefaultDisplacementThreshold`: a Float spring ends
/// this close to its target.
const double m3eDefaultVisibilityThreshold = 0.01;

/// The share of the way a spring between two widget states ends within:
/// [M3ESpringTweenBuilder]'s and [M3ESpringCurve]'s threshold, in progress
/// rather than in the value's own units, too small to see.
const double _progressThreshold = 0.001;

/// Springs [controller] to [target], from [from] (by default its value)
/// with [velocity] (by default its own), as a retargeted Compose
/// `Animatable` does.
///
/// Compose ends a spring once it is within its visibility threshold of the
/// target and snaps it there. This ends once the displacement and the
/// velocity (scaled by the spring's natural frequency) are both within
/// [visibilityThreshold], and snaps.
///
/// A bounded controller clamps the value to its bounds, so a spring that
/// overshoots needs an unbounded one.
TickerFuture m3eAnimateSpring(
  AnimationController controller,
  double target,
  SpringDescription spring, {
  double visibilityThreshold = m3eDefaultVisibilityThreshold,
  double? from,
  double? velocity,
}) {
  final omega = math.sqrt(spring.stiffness / spring.mass);
  return controller.animateWith(
    SpringSimulation(
      spring,
      from ?? controller.value,
      target,
      velocity ?? controller.velocity,
      tolerance: Tolerance(
        distance: visibilityThreshold,
        velocity: visibilityThreshold * omega,
      ),
      snapToEnd: true,
    ),
  );
}

/// A spring's path from rest at 0 to 1, as a [Curve] over [duration]: what
/// a Compose spring traces when nothing interrupts it, for the widgets
/// that take a duration and a curve ([AnimatedSwitcher], [AnimatedSize]).
///
/// The path is the same whatever the distance, so one curve serves every
/// animation with the same spring. It may pass 1 on the way, as the
/// spring does.
class M3ESpringCurve extends Curve {
  /// The curve of [spring].
  factory M3ESpringCurve(SpringDescription spring) {
    final key = (spring.mass, spring.stiffness, spring.damping);
    return _cache[key] ??= M3ESpringCurve._of(spring);
  }

  M3ESpringCurve._of(SpringDescription spring)
    : _simulation = SpringSimulation(
        spring,
        0,
        1,
        0,
        tolerance: Tolerance(
          distance: _progressThreshold,
          velocity:
              _progressThreshold * math.sqrt(spring.stiffness / spring.mass),
        ),
      ) {
    var seconds = 0.0;
    while (!_simulation.isDone(seconds) && seconds < 10) {
      seconds += 0.001;
    }
    _seconds = math.max(seconds, 0.001);
  }

  static final Map<(double, double, double), M3ESpringCurve> _cache = {};

  final SpringSimulation _simulation;
  late final double _seconds;

  /// How long the spring takes to settle.
  Duration get duration => Duration(
    microseconds: (_seconds * Duration.microsecondsPerSecond).round(),
  );

  /// This curve inside an animation that lasts [total]: the spring over
  /// the first [duration] of it, then at rest at 1.
  Curve within(Duration total) => total <= duration
      ? this
      : Interval(
          0,
          duration.inMicroseconds / total.inMicroseconds,
          curve: this,
        );

  @override
  double transformInternal(double t) => _simulation.x(t * _seconds);
}

/// An implicit animation, as [TweenAnimationBuilder], that springs to each
/// new [Tween.end] with [spring], as Compose's `animate*AsState` does: from
/// wherever it is, so a new target takes over from the running animation,
/// and a number keeps its speed. With no [spring] (under reduced motion)
/// it is at the target at once.
///
/// As with [TweenAnimationBuilder], a [Tween.begin] on the first build is
/// where it starts from; without one it starts at the target.
class M3ESpringTweenBuilder<T extends Object?> extends StatefulWidget {
  /// Creates a builder that springs to [tween]'s end with [spring].
  const M3ESpringTweenBuilder({
    super.key,
    required this.tween,
    required this.spring,
    required this.builder,
    this.child,
  });

  /// The value to spring to, its [Tween.end], and how to interpolate.
  final Tween<T> tween;

  /// The spring, or null to jump.
  final SpringDescription? spring;

  /// Builds the widget for the current value.
  final ValueWidgetBuilder<T> builder;

  /// A widget passed to [builder] that does not depend on the value.
  final Widget? child;

  @override
  State<M3ESpringTweenBuilder<T>> createState() =>
      _M3ESpringTweenBuilderState<T>();
}

class _M3ESpringTweenBuilderState<T extends Object?>
    extends State<M3ESpringTweenBuilder<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late Tween<T> _tween;

  T get _value => _tween.transform(_progress.value);

  @override
  void initState() {
    super.initState();
    _tween = widget.tween;
    _tween.begin ??= _tween.end;
    if (_tween.begin != _tween.end) _spring(0);
  }

  @override
  void didUpdateWidget(M3ESpringTweenBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final end = widget.tween.end;
    if (widget.spring == null) {
      _progress.stop();
      _tween = widget.tween..begin = end;
      _progress.value = 1;
      return;
    }
    if (end == _tween.end) return;
    final current = _value;
    // A number keeps its speed, in its own units, as Compose's do.
    var velocity = 0.0;
    final oldBegin = _tween.begin;
    final oldEnd = _tween.end;
    if (current is double &&
        end is double &&
        oldBegin is double &&
        oldEnd is double &&
        (end - current).abs() > 1e-9) {
      velocity = _progress.velocity * (oldEnd - oldBegin) / (end - current);
    }
    _tween = widget.tween..begin = current;
    _spring(velocity);
  }

  void _spring(double velocity) {
    final spring = widget.spring;
    if (spring == null) {
      _progress.value = 1;
      return;
    }
    final omega = math.sqrt(spring.stiffness / spring.mass);
    _progress.animateWith(
      SpringSimulation(
        spring,
        0,
        1,
        velocity,
        tolerance: Tolerance(
          distance: _progressThreshold,
          velocity: _progressThreshold * omega,
        ),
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
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    builder: (context, child) => widget.builder(context, _value, child),
    child: widget.child,
  );
}
