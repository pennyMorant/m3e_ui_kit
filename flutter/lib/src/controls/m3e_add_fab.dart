import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_motion.dart';

/// Shadowless large circular M3 Expressive `+` FAB with spring pop-out and
/// haptic feedback.
///
/// To assistive tech it is a button, named by its [tooltip]: as Flutter's
/// and Compose's FABs, it leaves its name to the caller. Its press ripple is
/// a Compose FAB's: the theme ripple in the FAB's content colour (its
/// `Surface` provides it as `LocalContentColor`, FloatingActionButton.kt) at
/// the pressed state's 10% (`StateTokens.PressedStateLayerOpacity`,
/// Ripple.kt).
class M3EAddFab extends StatefulWidget {
  const M3EAddFab({
    super.key,
    required this.onPressed,
    this.expanded = false,
    this.icon = Icons.add_rounded,
    this.tooltip,
    this.size = 64,
  });

  final VoidCallback? onPressed;
  final bool expanded;
  final IconData icon;
  final String? tooltip;
  final double size;

  @override
  State<M3EAddFab> createState() => _M3EAddFabState();
}

class _M3EAddFabState extends State<M3EAddFab>
    with SingleTickerProviderStateMixin {
  /// Compose's `StateTokens.PressedStateLayerOpacity`.
  static const double _pressedRippleAlpha = 0.10;

  late final AnimationController _popController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(covariant M3EAddFab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded && !m3eReducedMotionOf(context)) {
      _popController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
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
    final morphDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final pressDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 90);

    final button = Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: AnimatedBuilder(
        animation: _popController,
        builder: (context, child) {
          final popScale = disableAnimations
              ? 1.0
              : 0.93 +
                    0.07 * Curves.easeOutBack.transform(_popController.value);
          return AnimatedScale(
            scale: _pressed && enabled ? 0.93 : popScale,
            duration: pressDuration,
            curve: M3EEasing.easeOutCubic,
            child: child,
          );
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: widget.expanded ? 1.0 : 0.0),
          duration: morphDuration,
          curve: M3EEasing.easeOutCubic,
          builder: (context, t, _) {
            final bg = Color.lerp(defaultBg, cs.primary, t)!;
            final fg = Color.lerp(defaultFg, cs.onPrimary, t)!;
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
                            setState(() => _pressed = value);
                          }
                        }
                      : null,
                  customBorder: const CircleBorder(),
                  splashColor: fg.withValues(alpha: _pressedRippleAlpha),
                  highlightColor: Colors.transparent,
                  child: Center(
                    child: Transform.rotate(
                      angle: t * 0.7853981633974483,
                      child: Icon(widget.icon, size: 28, color: fg),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    // A button, as RawMaterialButton (behind FloatingActionButton) marks
    // itself; the tooltip inside it, so its message names this node.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      child: widget.tooltip == null || widget.tooltip!.isEmpty
          ? button
          : Tooltip(message: widget.tooltip!, child: button),
    );
  }
}
