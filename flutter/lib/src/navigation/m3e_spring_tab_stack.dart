import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_primitives.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_tokens.g.dart';

/// A state-preserving top-level tab viewport that transitions directly between
/// any two tabs with a full-screen horizontal slide and a restrained Material 3
/// Expressive spring micro-rebound, skipping intermediate tabs on jumps.
///
/// Each tab slot keeps a structurally constant wrapper tree across idle,
/// entering, exiting, and offstage states so Flutter never unmounts or resets
/// child scroll positions or entrance controllers. Also broadcasts
/// [M3ETabActivationScope] ticks so sculptural badges inside the newly active
/// tab can play a rotational settle accent.
class M3ESpringTabStack extends StatefulWidget {
  const M3ESpringTabStack({
    super.key,
    required this.currentIndex,
    required this.children,
    this.spring = defaultSpring,
    this.initialVelocity = M3ETokens.motionTabSpringInitialVelocity,
    this.disableAnimations,
  });

  /// Restrained M3 Expressive spatial spring (zeta ~ 0.81): crisp full-screen
  /// glide with a subtle ~5-6dp micro-rebound settle.
  static const SpringDescription defaultSpring = SpringDescription(
    mass: M3ETokens.motionTabSpringMass,
    stiffness: M3ETokens.motionTabSpringStiffness,
    damping: M3ETokens.motionTabSpringDamping,
  );

  final int currentIndex;
  final List<Widget> children;
  final SpringDescription spring;
  final double initialVelocity;
  final bool? disableAnimations;

  @override
  State<M3ESpringTabStack> createState() => _M3ESpringTabStackState();
}

class _M3ESpringTabStackState extends State<M3ESpringTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<int> _tabActivationTicks;
  int? _exitingIndex;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _tabActivationTicks = List<int>.filled(widget.children.length, 0);
    _controller = AnimationController.unbounded(vsync: this, value: 1.0)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _exitingIndex != null) {
          setState(() => _exitingIndex = null);
        }
      });
  }

  @override
  void didUpdateWidget(covariant M3ESpringTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.children.length != widget.children.length) {
      _tabActivationTicks = List<int>.filled(widget.children.length, 0);
      _exitingIndex = null;
      _controller.value = 1.0;
      return;
    }
    if (oldWidget.currentIndex != widget.currentIndex) {
      final safeIndex = widget.currentIndex.clamp(
        0,
        _tabActivationTicks.length - 1,
      );
      _tabActivationTicks[safeIndex] += 1;
      final disable = widget.disableAnimations ?? m3eReducedMotionOf(context);
      if (disable) {
        _exitingIndex = null;
        _controller.value = 1.0;
      } else {
        _exitingIndex = oldWidget.currentIndex.clamp(
          0,
          _tabActivationTicks.length - 1,
        );
        // Later tabs come in from the end side: the right, or the left in
        // right-to-left layouts, where the nav bar's later items are.
        final forward = safeIndex > _exitingIndex! ? 1 : -1;
        _direction = Directionality.of(context) == TextDirection.rtl
            ? -forward
            : forward;
        _controller.animateWith(
          SpringSimulation(
            widget.spring,
            0.0,
            1.0,
            widget.initialVelocity,
            tolerance: const Tolerance(
              distance: M3ETokens.motionTabSpringVisibilityThreshold,
              velocity: M3ETokens.motionTabSpringVisibilityThreshold,
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final isAnimating = _controller.isAnimating;
              final enterDx = isAnimating
                  ? _direction * (1.0 - t) * width
                  : 0.0;
              final exitProgress = t.clamp(0.0, 1.0);
              final exitDx = -_direction * exitProgress * width;
              final exitOpacity =
                  (1.0 -
                          (exitProgress *
                              M3ETokens.motionTabSpringExitFadeFactor))
                      .clamp(0.0, 1.0);

              return Stack(
                fit: StackFit.expand,
                children: [
                  for (var index = 0; index < widget.children.length; index++)
                    _buildSlot(
                      index: index,
                      child: widget.children[index],
                      isAnimating: isAnimating,
                      enterDx: enterDx,
                      exitDx: exitDx,
                      exitOpacity: exitOpacity,
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSlot({
    required int index,
    required Widget child,
    required bool isAnimating,
    required double enterDx,
    required double exitDx,
    required double exitOpacity,
  }) {
    // An index out of range shows the nearest tab, as in the KMP kit.
    final isCurrent =
        index == widget.currentIndex.clamp(0, widget.children.length - 1);
    final isExiting = index == _exitingIndex && !isCurrent;
    final visible = isCurrent || isExiting;
    final dx = isExiting ? exitDx : (isCurrent && isAnimating ? enterDx : 0.0);
    final opacity = isExiting ? exitOpacity : 1.0;

    return Offstage(
      key: ValueKey('m3e-tab-slot-$index'),
      offstage: !visible,
      child: IgnorePointer(
        ignoring: !isCurrent,
        child: Transform.translate(
          offset: Offset(dx, 0),
          child: Opacity(
            opacity: opacity,
            child: M3ETabActivationScope(
              activationTick: index < _tabActivationTicks.length
                  ? _tabActivationTicks[index]
                  : 0,
              child: TickerMode(enabled: isCurrent, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
