import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../primitives/m3e_primitives.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_tokens.g.dart';

/// A state-preserving top-level tab viewport that transitions directly between
/// any two tabs with a full-screen horizontal slide and a restrained Material 3
/// Expressive spring micro-rebound, skipping intermediate tabs on jumps: the
/// KMP kit's `M3ESpringSlideTabStack`.
///
/// Tabs are built lazily, as KMP composes them: only the current tab at
/// first, and each other tab when it is first switched to. A tab that has
/// been built stays in the tree, offstage while it is not showing, so it
/// keeps its state and scroll positions. Tickers are off in every tab but
/// the current one (KMP: `LocalM3ETabActive` false), which pauses their
/// animations. Each switch also raises the new tab's [M3ETabActivationScope]
/// tick, so badges inside it play their pop.
class M3ESpringSlideTabStack extends StatefulWidget {
  /// Creates a tab stack that shows [children] at [currentIndex].
  const M3ESpringSlideTabStack({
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

  /// The index of the tab to show. An index out of range shows the nearest
  /// tab.
  final int currentIndex;

  /// The tabs. A later tab slides in from the end side, an earlier one from
  /// the start side.
  ///
  /// Changing how many there are starts the stack over: the current tab
  /// shows at once, without a slide.
  final List<Widget> children;

  /// The spring that slides the new tab in. Defaults to [defaultSpring].
  final SpringDescription spring;

  /// The slide's starting velocity, in widths of the stack per second.
  /// Defaults to 0.4.
  final double initialVelocity;

  /// Whether a switch shows the new tab at once, without a slide; when null,
  /// it does so when the platform asks for reduced motion.
  final bool? disableAnimations;

  @override
  State<M3ESpringSlideTabStack> createState() => _M3ESpringSlideTabStackState();
}

class _M3ESpringSlideTabStackState extends State<M3ESpringSlideTabStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<int> _tabActivationTicks;

  /// Which tabs have been built: the current one, and every one switched to
  /// since (KMP's `visited`).
  late List<bool> _visited;
  int? _exitingIndex;
  int _direction = 1;

  /// An index out of range shows the nearest tab, as in the KMP kit.
  int _safeIndex(int index) => index.clamp(0, widget.children.length - 1);

  @override
  void initState() {
    super.initState();
    _tabActivationTicks = List<int>.filled(widget.children.length, 0);
    _visited = [
      for (var i = 0; i < widget.children.length; i++)
        i == _safeIndex(widget.currentIndex),
    ];
    _controller = AnimationController.unbounded(vsync: this, value: 1.0)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _exitingIndex != null) {
          setState(() => _exitingIndex = null);
        }
      });
  }

  @override
  void didUpdateWidget(covariant M3ESpringSlideTabStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final length = widget.children.length;
    if (oldWidget.children.length != length) {
      // As KMP, which remembers its state per tab count: ticks start over,
      // and the current tab shows at rest. Built tabs that still exist stay
      // built (KMP drops them and restores their saveable state on the next
      // visit; Flutter has no such holder, so they keep their whole state).
      _tabActivationTicks = List<int>.filled(length, 0);
      _visited = [
        for (var i = 0; i < length; i++)
          (i < _visited.length && _visited[i]) ||
              (length > 0 && i == _safeIndex(widget.currentIndex)),
      ];
      _exitingIndex = null;
      _controller.value = 1.0;
      return;
    }
    if (length == 0) return;
    final safeIndex = _safeIndex(widget.currentIndex);
    final previousIndex = _safeIndex(oldWidget.currentIndex);
    // KMP compares the clamped indices: 7 then 8 of three tabs is no switch.
    if (previousIndex != safeIndex) {
      _visited[safeIndex] = true;
      _tabActivationTicks[safeIndex] += 1;
      final disable = widget.disableAnimations ?? m3eReducedMotionOf(context);
      if (disable) {
        _exitingIndex = null;
        _controller.value = 1.0;
      } else {
        _exitingIndex = previousIndex;
        // Later tabs come in from the end side: the right, or the left in
        // right-to-left layouts, where the nav bar's later items are.
        final forward = safeIndex > previousIndex ? 1 : -1;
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
    final isCurrent = index == _safeIndex(widget.currentIndex);
    final isExiting = index == _exitingIndex && !isCurrent;
    final visible = isCurrent || isExiting;
    final dx = isExiting ? exitDx : (isCurrent && isAnimating ? enterDx : 0.0);
    final opacity = isExiting ? exitOpacity : 1.0;

    return Offstage(
      key: ValueKey('m3e-tab-slot-$index'),
      offstage: !visible,
      child: Transform.translate(
        offset: Offset(dx, 0),
        // The tab sliding out takes the touches that land on it and passes
        // none on, as KMP's consumes them; inside the translation, so only
        // where it is drawn.
        child: AbsorbPointer(
          absorbing: !isCurrent,
          child: Opacity(
            opacity: opacity,
            child: M3ETabActivationScope(
              activationTick: index < _tabActivationTicks.length
                  ? _tabActivationTicks[index]
                  : 0,
              child: TickerMode(
                enabled: isCurrent,
                // Not built until the tab is first switched to.
                child: _visited[index] ? child : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
