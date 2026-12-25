import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';

/// The KMP kit's skeleton pulse (`rememberPulseAlpha`,
/// M3ELoadingPrimitives.kt), for the Flutter kit's placeholders. Not
/// exported: `M3EPageSkeleton` and `M3EPulseBox` wrap themselves in it.
///
/// [child] fades between 55% and 100% opacity, 1.2 seconds each way, on
/// Compose's `FastOutSlowInEasing`. It holds still at 85% under reduced
/// motion, and where tickers are off, as in a tab of `M3ESpringSlideTabStack`
/// that is not showing (KMP: `LocalM3ETabActive` false).
///
/// The fade changes only the opacity of a layer of its own, so the pulse
/// repaints neither [child] nor what is around it.
class M3EPulseShimmer extends StatefulWidget {
  /// Creates a pulse around [child].
  const M3EPulseShimmer({super.key, required this.child});

  /// The widget that pulses.
  final Widget child;

  @override
  State<M3EPulseShimmer> createState() => _M3EPulseShimmerState();
}

class _M3EPulseShimmerState extends State<M3EPulseShimmer>
    with SingleTickerProviderStateMixin {
  // The KMP kit's pulse: 0.55 to 1 and back over 1200ms each way, on
  // Compose's FastOutSlowInEasing (Flutter's fastOutSlowIn has the same
  // control points, 0.4, 0, 0.2, 1).
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.55,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.fastOutSlowIn));

  /// The KMP kit's still alpha under reduced motion.
  static const double _stillOpacity = 0.85;

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // As KMP's rememberPulseAlpha: still under reduced motion, and where
    // tickers are off, as in a tab of M3ESpringSlideTabStack that is not
    // showing (KMP: LocalM3ETabActive false). It then asks for no frames,
    // and starts again from 0.55, as KMP's new transition does.
    _still =
        m3eReducedMotionOf(context) || !TickerMode.valuesOf(context).enabled;
    if (_still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller
        ..value = 0
        ..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still) {
      return Opacity(opacity: _stillOpacity, child: widget.child);
    }
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
