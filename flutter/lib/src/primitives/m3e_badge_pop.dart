import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';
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
/// scale.animateTo(1f, scaleSpec)  // the theme's fast spatial spring
/// rotation.animateTo(0f, turnSpec) // its default spatial spring
/// ```
///
/// and draws the whole badge, shape and icon, through
/// `graphicsLayer { scaleX; scaleY; rotationZ }` about its centre. The two
/// `animateTo` calls suspend one after the other, so the badge keeps its 10°
/// counter-clockwise tilt while it scales up, and turns upright only once the
/// scale spring has ended. Here the springs are [M3EMotionScheme]'s.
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

  @override
  State<M3EBadgePop> createState() => _M3EBadgePopState();
}

class _M3EBadgePopState extends State<M3EBadgePop>
    with TickerProviderStateMixin {
  // KMP's two Animatables; the springs may overshoot, so unbounded.
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  late final AnimationController _degrees = AnimationController.unbounded(
    vsync: this,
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

  /// KMP's pop: snap to the tilted, smaller badge, spring the scale back,
  /// and only once it has ended turn upright. Setting the values stops a
  /// pop under way, whose turn then never starts: a new pop cuts it short.
  void _pop() {
    if (m3eReducedMotionOf(context)) return;
    final motion = M3EMotionScheme.of(context);
    _scale.value = M3EBadgePop.fromScale;
    _degrees.value = M3EBadgePop.fromDegrees;
    m3eAnimateSpring(_scale, 1, motion.fastSpatial).then((_) {
      if (mounted) m3eAnimateSpring(_degrees, 0, motion.defaultSpatial);
    });
  }

  @override
  void dispose() {
    _scale.dispose();
    _degrees.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scale, _degrees]),
      builder: (context, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationZ(_degrees.value * math.pi / 180)
          ..scaleByDouble(_scale.value, _scale.value, 1, 1),
        child: child,
      ),
      child: widget.child,
    );
  }
}
