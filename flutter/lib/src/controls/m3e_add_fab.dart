import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../primitives/m3e_state_layer.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';

/// Shadowless large circular M3 Expressive `+` FAB with an overshooting pop
/// and haptic feedback.
///
/// To assistive tech it is a button, named by its [tooltip]: as Flutter's
/// and Compose's FABs, it leaves its name to the caller. Its press ripple is
/// a Compose FAB's: the theme ripple in the FAB's content colour (its
/// `Surface` provides it as `LocalContentColor`, FloatingActionButton.kt) at
/// the pressed state's 10% (`StateTokens.PressedStateLayerOpacity`,
/// Ripple.kt).
class M3EAddFab extends StatefulWidget {
  /// Creates an add FAB.
  const M3EAddFab({
    super.key,
    required this.onPressed,
    this.expanded = false,
    this.icon = Icons.add_rounded,
    this.tooltip,
    this.size = 64,
  });

  /// Called when the FAB is tapped, after a light haptic.
  ///
  /// When null, the FAB is disabled. As the KMP FAB, it is then Material's
  /// disabled FAB (Material Components' M3 FAB colours, as Compose's FAB
  /// has no disabled state): an `onSurface` 12% container with an
  /// `onSurface` 38% icon, as a disabled button's.
  final VoidCallback? onPressed;

  /// Whether what the FAB opens is open. Defaults to false.
  ///
  /// Collapsed, the FAB takes the theme's floating action button colors, or
  /// else primaryContainer with an onPrimaryContainer icon. Expanded, it
  /// turns primary, with an onPrimary icon turned 45 degrees (a `+` becomes
  /// an `×`). Changing it animates the colors and the turn, and plays the
  /// pop, unless the platform asks for reduced motion.
  final bool expanded;

  /// The icon, 28 logical pixels. Defaults to [Icons.add_rounded].
  final IconData icon;

  /// The tooltip a long press shows, which also names the FAB to assistive
  /// tech; no tooltip and no name when null or empty.
  final String? tooltip;

  /// The FAB's diameter, in logical pixels. Defaults to 64.
  final double size;

  @override
  State<M3EAddFab> createState() => _M3EAddFabState();
}

class _M3EAddFabState extends State<M3EAddFab>
    with SingleTickerProviderStateMixin {
  /// Compose's `StateTokens.PressedStateLayerOpacity`.
  static const double _pressedRippleAlpha = 0.10;

  /// The scale the FAB pops from, and shrinks to while pressed.
  static const double _popScale = 0.93;

  final GlobalKey<TooltipState> _tooltipKey = GlobalKey<TooltipState>();

  /// The long press a screen reader offers, as the KMP FAB's onLongClick: it
  /// opens the tooltip a touch long press opens, with the same haptic when
  /// the kit's haptics are on (Tooltip plays Feedback.forLongPress as a long
  /// press opens it).
  void _showTooltip() {
    final shown = _tooltipKey.currentState?.ensureTooltipVisible() ?? false;
    if (shown && M3EHaptics.enabled) Feedback.forLongPress(context);
  }

  /// The FAB's scale, as KMP's `Animatable`: the fast spatial spring may
  /// take it past 1, so unbounded.
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: 1,
  );
  bool _pressed = false;

  bool get _held => _pressed && widget.onPressed != null;

  /// Springs the scale to where the press puts it, from where it is: 93%
  /// while pressed, else 100%. Under reduced motion it jumps there.
  void _settleScale() {
    final target = _held ? _popScale : 1.0;
    if (m3eReducedMotionOf(context)) {
      _scale.value = target;
      return;
    }
    m3eAnimateSpring(_scale, target, M3EMotionScheme.of(context).fastSpatial);
  }

  @override
  void didUpdateWidget(covariant M3EAddFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The pop: from 93% on each change of expanded, never under reduced
    // motion.
    if (oldWidget.expanded != widget.expanded && !m3eReducedMotionOf(context)) {
      m3eAnimateSpring(
        _scale,
        _held ? _popScale : 1.0,
        M3EMotionScheme.of(context).fastSpatial,
        from: _popScale,
      );
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final defaultBg =
        Theme.of(context).floatingActionButtonTheme.backgroundColor ??
        cs.primaryContainer;
    final defaultFg =
        Theme.of(context).floatingActionButtonTheme.foregroundColor ??
        cs.onPrimaryContainer;
    final disableAnimations = m3eReducedMotionOf(context);
    final enabled = widget.onPressed != null;
    final motion = M3EMotionScheme.of(context);
    // As the KMP FAB: the colours with the default effects spring, in Oklab
    // (animateColorAsState), and the turn with the fast spatial spring.
    final colorSpring = disableAnimations ? null : motion.defaultEffects;
    final turnSpring = disableAnimations ? null : motion.fastSpatial;
    final targetBg = !enabled
        ? cs.onSurface.withValues(alpha: 0.12)
        : widget.expanded
        ? cs.primary
        : defaultBg;
    final targetFg = !enabled
        ? cs.onSurface.withValues(alpha: 0.38)
        : widget.expanded
        ? cs.onPrimary
        : defaultFg;

    final button = ScaleTransition(
      scale: _scale,
      child: M3ESpringTweenBuilder<Color?>(
        tween: M3EColorTween(end: targetBg),
        spring: colorSpring,
        builder: (context, animatedBg, _) => M3ESpringTweenBuilder<Color?>(
          tween: M3EColorTween(end: targetFg),
          spring: colorSpring,
          builder: (context, animatedFg, _) => M3ESpringTweenBuilder<double>(
            tween: Tween<double>(end: widget.expanded ? 45.0 : 0.0),
            spring: turnSpring,
            builder: (context, degrees, _) {
              final bg = animatedBg ?? targetBg;
              final fg = animatedFg ?? targetFg;
              return Material(
                color: bg,
                elevation: 0,
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: InkWell(
                    onTap: enabled
                        ? () {
                            M3EHaptics.lightImpact();
                            widget.onPressed!();
                          }
                        : null,
                    onHighlightChanged: enabled
                        ? (value) {
                            if (_pressed != value) {
                              _pressed = value;
                              _settleScale();
                            }
                          }
                        : null,
                    customBorder: const CircleBorder(),
                    splashColor: fg.withValues(alpha: _pressedRippleAlpha),
                    highlightColor: Colors.transparent,
                    hoverColor: fg.withValues(alpha: m3eHoverStateLayerOpacity),
                    focusColor: fg.withValues(alpha: m3eFocusStateLayerOpacity),
                    child: Center(
                      child: Transform.rotate(
                        angle: degrees * math.pi / 180,
                        child: Icon(widget.icon, size: 28, color: fg),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    // A button, as RawMaterialButton (behind FloatingActionButton) marks
    // itself; the tooltip inside it, so its message names this node, and its
    // long press, as the KMP FAB's.
    final tooltip = widget.tooltip;
    final hasTooltip = tooltip != null && tooltip.isNotEmpty;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      onLongPress: hasTooltip ? _showTooltip : null,
      child: hasTooltip
          ? Tooltip(
              key: _tooltipKey,
              message: tooltip,
              // Its long-press vibration follows the kit's haptics switch,
              // as the KMP FAB's.
              enableFeedback: M3EHaptics.enabled,
              child: button,
            )
          : button,
    );
  }
}
