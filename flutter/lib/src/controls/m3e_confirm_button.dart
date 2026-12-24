import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../theme/m3e_motion.dart';

enum M3EConfirmButtonState { idle, loading, success }

/// Expressive 4-state confirmation button (disabled / idle / loading / success)
/// with smooth shape morphing, tabular figures, round-cap spinner, and
/// path-drawn checkmark animation.
class M3EConfirmButton extends StatefulWidget {
  const M3EConfirmButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon = Icons.check_outlined,
    this.state = M3EConfirmButtonState.idle,
    this.loadingLabel,
    this.successLabel,
    this.backgroundColor,
    this.successBackgroundColor,
  });

  static const double height = 54;
  static const double radius = height / 2;
  static const double pressedRadius = 16;

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;
  final M3EConfirmButtonState state;
  final String? loadingLabel;
  final String? successLabel;
  final Color? backgroundColor;
  final Color? successBackgroundColor;

  @override
  State<M3EConfirmButton> createState() => _M3EConfirmButtonState();
}

class _M3EConfirmButtonState extends State<M3EConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _successPulseController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _successPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void dispose() {
    _successPulseController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant M3EConfirmButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != M3EConfirmButtonState.success &&
        widget.state == M3EConfirmButtonState.success) {
      M3EHaptics.mediumImpact();
      if (!MediaQuery.disableAnimationsOf(context)) {
        _successPulseController.forward(from: 0);
      }
    }
    if (widget.state != M3EConfirmButtonState.idle && _pressed) {
      _pressed = false;
    }
  }

  bool get _isBusy =>
      widget.state == M3EConfirmButtonState.loading ||
      widget.state == M3EConfirmButtonState.success;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final enabled = !_isBusy && widget.onPressed != null;

    final (targetBg, targetFg) = _resolveColors(cs, enabled: enabled);
    final targetRadius = _pressed && enabled
        ? M3EConfirmButton.pressedRadius
        : M3EConfirmButton.radius;
    final targetScale = _pressed && enabled ? 0.97 : 1.0;

    final morphDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 140);
    final colorDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final switchDuration = disableAnimations
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return SizedBox(
      width: double.infinity,
      height: M3EConfirmButton.height,
      child: AnimatedBuilder(
        animation: _successPulseController,
        builder: (context, child) {
          final pulse =
              math.sin(_successPulseController.value * math.pi) * 0.022;
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(end: targetScale),
            duration: morphDuration,
            curve: _pressed ? M3EEasing.easeOutCubic : Curves.easeOutBack,
            builder: (context, pressScale, inner) =>
                Transform.scale(scale: pressScale + pulse, child: inner),
            child: child,
          );
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: targetRadius),
          duration: morphDuration,
          curve: M3EEasing.easeOutCubic,
          builder: (context, borderRadius, _) {
            return TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: targetBg),
              duration: colorDuration,
              curve: M3EEasing.easeOutCubic,
              builder: (context, animatedBg, _) {
                final bg = animatedBg ?? targetBg;
                return TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: targetFg),
                  duration: colorDuration,
                  curve: M3EEasing.easeOutCubic,
                  builder: (context, animatedFg, _) {
                    final fg = animatedFg ?? targetFg;
                    return Listener(
                      onPointerDown: enabled
                          ? (_) {
                              M3EHaptics.selectionClick();
                              setState(() => _pressed = true);
                            }
                          : null,
                      onPointerUp: enabled
                          ? (_) => setState(() => _pressed = false)
                          : null,
                      onPointerCancel: enabled
                          ? (_) => setState(() => _pressed = false)
                          : null,
                      child: FilledButton(
                        onPressed: enabled ? widget.onPressed : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(
                            M3EConfirmButton.height,
                          ),
                          backgroundColor: bg,
                          foregroundColor: fg,
                          disabledBackgroundColor: bg,
                          disabledForegroundColor: fg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(borderRadius),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: switchDuration,
                          reverseDuration: disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 140),
                          switchInCurve: M3EEasing.easeOutCubic,
                          switchOutCurve: M3EEasing.easeInCubic,
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.94,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: _contentFor(
                            foregroundColor: fg,
                            disableAnimations: disableAnimations,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  (Color, Color) _resolveColors(ColorScheme cs, {required bool enabled}) {
    if (widget.state == M3EConfirmButtonState.success) {
      final bg = widget.successBackgroundColor ?? cs.tertiary;
      return (bg, _foregroundFor(bg, cs, fallback: cs.onTertiary));
    }
    if (widget.state == M3EConfirmButtonState.loading || enabled) {
      final bg = widget.backgroundColor ?? cs.primary;
      return (bg, _foregroundFor(bg, cs, fallback: cs.onPrimary));
    }
    return (
      cs.onSurface.withValues(alpha: 0.12),
      cs.onSurface.withValues(alpha: 0.38),
    );
  }

  Color _foregroundFor(Color bg, ColorScheme cs, {required Color fallback}) {
    if (bg == cs.primary) return cs.onPrimary;
    if (bg == cs.primaryContainer) return cs.onPrimaryContainer;
    if (bg == cs.tertiary) return cs.onTertiary;
    if (bg == cs.tertiaryContainer) return cs.onTertiaryContainer;
    if (bg == cs.secondary) return cs.onSecondary;
    if (bg == cs.secondaryContainer) return cs.onSecondaryContainer;
    if (bg == cs.error) return cs.onError;
    if (bg == cs.errorContainer) return cs.onErrorContainer;
    return fallback;
  }

  Widget _contentFor({
    required Color foregroundColor,
    required bool disableAnimations,
  }) {
    return switch (widget.state) {
      M3EConfirmButtonState.loading => _ButtonContent(
        key: const ValueKey('loading'),
        leading: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            strokeCap: StrokeCap.round,
            value: disableAnimations ? 0.72 : null,
            valueColor: AlwaysStoppedAnimation<Color>(
              foregroundColor.withValues(alpha: 0.9),
            ),
          ),
        ),
        label: widget.loadingLabel ?? widget.label,
        foregroundColor: foregroundColor,
      ),
      M3EConfirmButtonState.success => _ButtonContent(
        key: const ValueKey('success'),
        leading: _AnimatedCheckmark(
          color: foregroundColor,
          disableAnimations: disableAnimations,
        ),
        label: widget.successLabel ?? widget.label,
        foregroundColor: foregroundColor,
      ),
      M3EConfirmButtonState.idle => _ButtonContent(
        key: const ValueKey('idle'),
        leading: Icon(widget.icon, size: 20, color: foregroundColor),
        label: widget.label,
        foregroundColor: foregroundColor,
      ),
    };
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    super.key,
    required this.leading,
    required this.label,
    required this.foregroundColor,
  });

  final Widget leading;
  final String label;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = DefaultTextStyle.of(context).style.copyWith(
      color: foregroundColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        leading,
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: labelStyle,
          ),
        ),
      ],
    );
  }
}

class _AnimatedCheckmark extends StatefulWidget {
  const _AnimatedCheckmark({
    required this.color,
    required this.disableAnimations,
  });

  final Color color;
  final bool disableAnimations;

  @override
  State<_AnimatedCheckmark> createState() => _AnimatedCheckmarkState();
}

class _AnimatedCheckmarkState extends State<_AnimatedCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 260),
    );
    if (widget.disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final progress = M3EEasing.easeOutCubic.transform(_controller.value);
          return CustomPaint(
            painter: _CheckmarkPainter(progress: progress, color: widget.color),
          );
        },
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.2;

    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.24 * progress)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, ringPaint);

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.26, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.69)
      ..lineTo(size.width * 0.75, size.height * 0.34);

    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
