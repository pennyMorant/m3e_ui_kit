import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_tokens.g.dart';

/// Staggered entrance for the items of a list, as the KMP kit's
/// `M3EStaggeredEntrance`: each fades in and glides 12dp up, [delayPerItem]
/// after the one before.
///
/// When it is first built, [child] stays invisible for [index] times
/// [delayPerItem] (an index past 8 waits as long as 8), then fades in over
/// 220ms while it glides up 12dp over 260ms, both on Compose's
/// `EaseOutCubic`. It plays once. Under reduced motion [child] shows at once,
/// and an entrance under way when reduced motion turns on ends at once.
///
/// While invisible, [child] is still laid out, can still be tapped, and is
/// still read by screen readers, as with KMP's `graphicsLayer` alpha.
class M3EStaggeredEntrance extends StatefulWidget {
  /// Creates an entrance for the item at [index].
  const M3EStaggeredEntrance({
    super.key,
    required this.index,
    this.delayPerItem = const Duration(
      milliseconds: M3ETokens.motionStaggerDelayMs,
    ),
    required this.child,
  });

  /// The item's position in its list, which sets its delay.
  final int index;

  /// The delay added per index, KMP's `delayPerItemMs`. Defaults to 30ms.
  final Duration delayPerItem;

  /// The content that enters.
  final Widget child;

  @override
  State<M3EStaggeredEntrance> createState() => _M3EStaggeredEntranceState();
}

/// KMP's `StaggerGlide`: how far the item glides up, in logical pixels.
const double _glideDistance = 12;

/// KMP's fade, `tween(220)`.
const Duration _fadeDuration = Duration(milliseconds: 220);

/// KMP's glide, `tween(260)`.
const Duration _glideDuration = Duration(milliseconds: 260);

/// The highest index whose delay grows with it, as KMP's
/// `index.coerceAtMost(8)`.
const int _maxStaggeredIndex = 8;

class _M3EStaggeredEntranceState extends State<M3EStaggeredEntrance>
    with TickerProviderStateMixin {
  // Both run from 0 to 1, eased as they go: the opacity, and the share of
  // the glide done.
  late final AnimationController _fade = AnimationController(vsync: this);
  late final AnimationController _glide = AnimationController(vsync: this);
  Timer? _delay;
  bool? _reducedMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reducedMotion = m3eReducedMotionOf(context);
    if (reducedMotion == _reducedMotion) return;
    _reducedMotion = reducedMotion;
    // KMP's LaunchedEffect(index, reducedMotion).
    _run();
  }

  @override
  void didUpdateWidget(covariant M3EStaggeredEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index != oldWidget.index) _run();
  }

  /// KMP's effect: snap to the end under reduced motion, or wait for the
  /// item's delay and then animate to it. An entrance already done has
  /// nothing left to animate.
  void _run() {
    _delay?.cancel();
    _delay = null;
    if (_reducedMotion!) {
      _fade.value = 1;
      _glide.value = 1;
      return;
    }
    final steps = math.min(widget.index, _maxStaggeredIndex);
    final delay = widget.delayPerItem * math.max(steps, 0);
    if (delay > Duration.zero) {
      // A restarted effect holds the item where it is while it waits.
      _fade.stop();
      _glide.stop();
      _delay = Timer(delay, _animate);
    } else {
      _animate();
    }
  }

  void _animate() {
    _delay = null;
    if (_fade.value < 1) {
      _fade.animateTo(
        1,
        duration: _fadeDuration,
        curve: M3EEasing.easeOutCubic,
      );
    }
    if (_glide.value < 1) {
      _glide.animateTo(
        1,
        duration: _glideDuration,
        curve: M3EEasing.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _fade.dispose();
    _glide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      // KMP's graphicsLayer alpha hides the content from sight only.
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _glide,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (1 - _glide.value) * _glideDistance),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
