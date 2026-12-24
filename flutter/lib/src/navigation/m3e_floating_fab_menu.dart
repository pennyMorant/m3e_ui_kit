import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';

/// A single expandable action item inside [M3EFloatingFabMenu].
class M3EFabMenuAction {
  const M3EFabMenuAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? foregroundColor;
}

/// Expandable M3 Expressive FAB menu with staggered pill cascade and
/// shape-morphing squircle-to-circle toggle button.
class M3EFloatingFabMenu extends StatelessWidget {
  const M3EFloatingFabMenu({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.actions,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final List<M3EFabMenuAction> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        M3EFabActionsPanel(expanded: expanded, actions: actions),
        M3EFabButton(expanded: expanded, onPressed: onToggle),
      ],
    );
  }
}

/// Animated vertical stack of action pills with staggered M3 Expressive
/// cascade entrance.
class M3EFabActionsPanel extends StatefulWidget {
  const M3EFabActionsPanel({
    super.key,
    required this.expanded,
    required this.actions,
  });

  final bool expanded;
  final List<M3EFabMenuAction> actions;

  @override
  State<M3EFabActionsPanel> createState() => _M3EFabActionsPanelState();
}

class _M3EFabActionsPanelState extends State<M3EFabActionsPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 170),
      value: widget.expanded ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant M3EFabActionsPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded == widget.expanded) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _controller.value = widget.expanded ? 1.0 : 0.0;
    } else if (widget.expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isDismissed) {
          return const SizedBox.shrink();
        }
        final count = widget.actions.length;
        return IgnorePointer(
          ignoring: !widget.expanded,
          child: Column(
            key: const ValueKey('m3e-fab-actions'),
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _StaggeredFabPill(
                  controller: _controller,
                  reverseOrderIndex: (count - 1) - i,
                  totalCount: count,
                  label: widget.actions[i].label,
                  icon: widget.actions[i].icon,
                  backgroundColor:
                      widget.actions[i].backgroundColor ?? cs.primaryContainer,
                  foregroundColor:
                      widget.actions[i].foregroundColor ??
                      cs.onPrimaryContainer,
                  onTap: () {
                    M3EHaptics.selectionClick();
                    widget.actions[i].onTap();
                  },
                ),
              ],
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _StaggeredFabPill extends StatelessWidget {
  const _StaggeredFabPill({
    required this.controller,
    required this.reverseOrderIndex,
    required this.totalCount,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final AnimationController controller;
  final int reverseOrderIndex;
  final int totalCount;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final step = totalCount > 1 ? 0.14 : 0.0;
    final start = (reverseOrderIndex * step).clamp(0.0, 0.35);
    final end = (start + 0.65).clamp(0.0, 1.0);
    // Curves are applied directly to the controller value: this runs every
    // animation frame, and a CurvedAnimation built here would register a
    // status listener on the controller that is never removed.
    final reversing = controller.status == AnimationStatus.reverse;
    final Curve motionCurve = reversing
        ? Interval(0.0, 1.0 - start * 0.5, curve: M3EEasing.easeInCubic)
        : Interval(start, end, curve: Curves.easeOutBack);
    final Curve opacityCurve = reversing
        ? Curves.easeIn
        : Interval(
            start,
            (start + 0.45).clamp(0.0, 1.0),
            curve: Curves.easeOut,
          );

    final t = motionCurve.transform(controller.value);
    return Opacity(
      opacity: opacityCurve.transform(controller.value).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, lerpDouble(14, 0, t)!),
        child: Transform.scale(
          scale: lerpDouble(0.88, 1.0, t)!,
          alignment: Alignment.centerRight,
          child: _FabActionPill(
            label: label,
            icon: icon,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

/// 56x56 M3 Expressive FAB that smoothly morphs from 16dp squircle to circle
/// and rotates its `+` icon into `×` on expand.
class M3EFabButton extends StatefulWidget {
  const M3EFabButton({
    super.key,
    required this.expanded,
    required this.onPressed,
    this.collapsedIcon = Icons.add_rounded,
    this.expandedIcon = Icons.close_rounded,
  });

  final bool expanded;
  final VoidCallback onPressed;
  final IconData collapsedIcon;
  final IconData expandedIcon;

  @override
  State<M3EFabButton> createState() => _M3EFabButtonState();
}

class _M3EFabButtonState extends State<M3EFabButton>
    with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant M3EFabButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded &&
        !MediaQuery.disableAnimationsOf(context)) {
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
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isDark = cs.brightness == Brightness.dark;
    final useRotateMorph =
        widget.collapsedIcon == Icons.add_rounded &&
        widget.expandedIcon == Icons.close_rounded;
    final pressDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 90);

    return AnimatedBuilder(
      animation: _popController,
      builder: (context, child) {
        final popScale = disableAnimations
            ? 1.0
            : 0.93 + 0.07 * Curves.easeOutBack.transform(_popController.value);
        return AnimatedScale(
          scale: _pressed ? 0.93 : popScale,
          duration: pressDuration,
          curve: M3EEasing.easeOutCubic,
          child: child,
        );
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: widget.expanded ? 1.0 : 0.0),
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: M3EEasing.easeOutCubic,
        builder: (context, t, _) {
          final radius = BorderRadius.circular(lerpDouble(16, 28, t)!);
          final bg = Color.lerp(defaultBg, cs.primary, t)!;
          final fg = Color.lerp(defaultFg, cs.onPrimary, t)!;

          return Material(
            color: bg,
            elevation: lerpDouble(6, 8, t)!,
            shadowColor: cs.shadow.withValues(alpha: isDark ? 0.45 : 0.20),
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: 56,
              height: 56,
              child: InkWell(
                onTap: () {
                  M3EHaptics.lightImpact();
                  widget.onPressed();
                },
                onHighlightChanged: (value) {
                  if (_pressed != value) {
                    setState(() => _pressed = value);
                  }
                },
                borderRadius: radius,
                splashColor: fg.withValues(alpha: 0.14),
                highlightColor: Colors.transparent,
                child: Center(
                  child: useRotateMorph
                      ? Transform.rotate(
                          angle: t * 0.7853981633974483,
                          child: Icon(Icons.add_rounded, size: 26, color: fg),
                        )
                      : AnimatedSwitcher(
                          duration: disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          child: Icon(
                            widget.expanded
                                ? widget.expandedIcon
                                : widget.collapsedIcon,
                            key: ValueKey(widget.expanded),
                            color: fg,
                          ),
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FabActionPill extends StatelessWidget {
  const _FabActionPill({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    return Material(
      color: backgroundColor,
      elevation: 4,
      shadowColor: cs.shadow.withValues(alpha: isDark ? 0.42 : 0.16),
      shape: StadiumBorder(
        side: BorderSide(
          color: cs.outlineVariant.withValues(alpha: isDark ? 0.24 : 0.16),
          width: 0.6,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: foregroundColor),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.m3eTypography.label.copyWith(
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
