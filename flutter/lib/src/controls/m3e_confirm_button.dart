import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../platform/m3e_haptics.dart';
import '../platform/m3e_strings.dart';
import '../theme/m3e_motion.dart';
import '../theme/m3e_typography.dart';
import 'm3e_press_shape.dart';

/// The states of an [M3EConfirmButton].
enum M3EConfirmButtonState {
  /// Ready: shows the label, and the icon if there is one, and takes presses.
  idle,

  /// Working: shows a spinner, with the loading label if there is one, and
  /// takes no presses.
  loading,

  /// Done: shows a checkmark beside the success label in the success colors,
  /// and takes no presses.
  success,
}

/// Full-width pill confirm button, as the KMP kit's `M3EConfirmButton`
/// (Compose's Expressive `Button` with `ButtonDefaults.shapesFor(52.dp)`):
/// an `actionLabel` in `onPrimary` on `primary` that plays a light haptic
/// when pressed, its corners squeezing to 12dp while it is held, on the
/// theme's default effects spring (at once under reduced motion). While
/// [state] is loading it takes no presses but keeps its colours, and shows
/// a 20dp spinner alone. Assistive tech still hears its name then (the
/// [loadingLabel], or else [label]), that it is in progress ("In progress",
/// or in Chinese "进行中" / "處理中", as the KMP button says) and that it is
/// disabled; the spinner adds nothing to it.
///
/// Beyond the KMP button, all off by default: a leading [icon], a
/// [loadingLabel] beside the spinner, [backgroundColor], and a success
/// state (`tertiary` or [successBackgroundColor], a drawn checkmark beside
/// [successLabel], a medium haptic and a short pulse).
class M3EConfirmButton extends StatefulWidget {
  /// Creates a confirm button labelled [label].
  const M3EConfirmButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.icon,
    this.state = M3EConfirmButtonState.idle,
    this.loadingLabel,
    this.successLabel,
    this.backgroundColor,
    this.successBackgroundColor,
  });

  /// The button's least height, in logical pixels: 52. A label too long for
  /// one line, as with large text, wraps and makes the button higher.
  static const double height = 52;

  /// The corner radius of the button's pill shape at rest: half its
  /// [height].
  static const double radius = height / 2;

  /// The loading spinner's diameter.
  static const double spinnerSize = 20;

  /// Called when the button is pressed while idle, after a light haptic.
  ///
  /// When null, the button is disabled, and while idle it takes Compose's
  /// disabled colors.
  final VoidCallback? onPressed;

  /// The action's name: shown while idle, and in the success state when
  /// [successLabel] is null. While loading without a [loadingLabel], screen
  /// readers still read it.
  final String label;

  /// An 18-logical-pixel icon before [label] while idle; none when null.
  final IconData? icon;

  /// Whether the button is idle, loading or done. Defaults to
  /// [M3EConfirmButtonState.idle].
  ///
  /// Going into or out of [M3EConfirmButtonState.success] fades the colors
  /// and the content over, unless the platform asks for reduced motion;
  /// other changes show at once. Going into it also plays a medium haptic.
  final M3EConfirmButtonState state;

  /// Text beside the spinner while loading; the spinner shows alone when
  /// null.
  final String? loadingLabel;

  /// The label in the success state; [label] when null.
  final String? successLabel;

  /// The fill while idle or loading; the scheme's primary when null.
  ///
  /// When it is one of the scheme's primary, secondary, tertiary or error
  /// colors, or their containers, the label takes the matching on-color;
  /// otherwise onPrimary.
  final Color? backgroundColor;

  /// The fill in the success state; the scheme's tertiary when null.
  ///
  /// The label's color follows it as for [backgroundColor], with onTertiary
  /// for any other color.
  final Color? successBackgroundColor;

  @override
  State<M3EConfirmButton> createState() => _M3EConfirmButtonState();
}

class _M3EConfirmButtonState extends State<M3EConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _successPulseController;

  /// Whether this update goes into or out of success. Only the success state
  /// animates; the KMP button changes at once.
  bool _animateChange = false;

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
    _animateChange =
        oldWidget.state != widget.state &&
        (oldWidget.state == M3EConfirmButtonState.success ||
            widget.state == M3EConfirmButtonState.success);
    if (oldWidget.state != M3EConfirmButtonState.success &&
        widget.state == M3EConfirmButtonState.success) {
      M3EHaptics.mediumImpact();
      if (!m3eReducedMotionOf(context)) {
        _successPulseController.forward(from: 0);
      }
    }
  }

  bool get _isBusy =>
      widget.state == M3EConfirmButtonState.loading ||
      widget.state == M3EConfirmButtonState.success;

  /// As the KMP button's onClick: the haptic on release, then the callback.
  void _handlePressed() {
    M3EHaptics.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disableAnimations = m3eReducedMotionOf(context);
    final enabled = !_isBusy && widget.onPressed != null;
    final animate = _animateChange && !disableAnimations;

    final (targetBg, targetFg) = _resolveColors(cs, enabled: enabled);
    final colorDuration = animate
        ? const Duration(milliseconds: 200)
        : Duration.zero;

    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: M3EConfirmButton.height,
      ),
      child: AnimatedBuilder(
        animation: _successPulseController,
        builder: (context, child) => Transform.scale(
          scale: 1 + math.sin(_successPulseController.value * math.pi) * 0.022,
          child: child,
        ),
        child: TweenAnimationBuilder<Color?>(
          tween: M3EColorTween(end: targetBg),
          duration: colorDuration,
          curve: M3EEasing.easeOutCubic,
          builder: (context, animatedBg, _) {
            final bg = animatedBg ?? targetBg;
            return TweenAnimationBuilder<Color?>(
              tween: M3EColorTween(end: targetFg),
              duration: colorDuration,
              curve: M3EEasing.easeOutCubic,
              builder: (context, animatedFg, _) {
                final fg = animatedFg ?? targetFg;
                // ButtonDefaults.shapesFor(52.dp): fully round, squeezing
                // to 12dp while pressed.
                return M3EPressShape(
                  pressedShape: m3eMediumPressedShape,
                  builder: (context, states, shape) => FilledButton(
                    onPressed: enabled ? _handlePressed : null,
                    statesController: states,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(
                        M3EConfirmButton.height,
                      ),
                      // Compose's ButtonDefaults.ContentPadding.
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      backgroundColor: bg,
                      foregroundColor: fg,
                      disabledBackgroundColor: bg,
                      disabledForegroundColor: fg,
                      shape: shape,
                      animationDuration: Duration.zero,
                    ),
                    child: AnimatedSwitcher(
                      duration: animate
                          ? const Duration(milliseconds: 220)
                          : Duration.zero,
                      reverseDuration: animate
                          ? const Duration(milliseconds: 140)
                          : Duration.zero,
                      switchInCurve: M3EEasing.easeOutCubic,
                      switchOutCurve: M3EEasing.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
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
        ),
      ),
    );
  }

  /// Compose's `ButtonDefaults.buttonColors()`, which the KMP button uses;
  /// while loading it keeps the enabled colours.
  (Color, Color) _resolveColors(ColorScheme cs, {required bool enabled}) {
    if (widget.state == M3EConfirmButtonState.success) {
      final bg = widget.successBackgroundColor ?? cs.tertiary;
      return (bg, _foregroundFor(bg, cs, fallback: cs.onTertiary));
    }
    if (widget.state == M3EConfirmButtonState.loading || enabled) {
      final bg = widget.backgroundColor ?? cs.primary;
      return (bg, _foregroundFor(bg, cs, fallback: cs.onPrimary));
    }
    // FilledButtonTokens: DisabledContainerColor onSurface at 0.1,
    // DisabledLabelTextColor onSurfaceVariant at 0.38.
    return (
      cs.onSurface.withValues(alpha: 0.1),
      cs.onSurfaceVariant.withValues(alpha: 0.38),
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
      // The button keeps its name while it works: the loading label shows
      // and names it, or else the action's label does. The spinner's own
      // semantics (a loading spinner role, or a 72% value under reduced
      // motion) would stand in for the name, so it has none; the button
      // says it is in progress instead, as the KMP button does.
      M3EConfirmButtonState.loading => Semantics(
        key: const ValueKey('loading'),
        label: widget.loadingLabel == null ? widget.label : null,
        value: M3EString.inProgress.of(context),
        child: _ButtonContent(
          leading: ExcludeSemantics(
            child: SizedBox.square(
              dimension: M3EConfirmButton.spinnerSize,
              // Compose's indeterminate CircularProgressIndicator: a round
              // cap, no track, the stroke inside the bounds.
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                strokeCap: StrokeCap.round,
                strokeAlign: CircularProgressIndicator.strokeAlignInside,
                backgroundColor: Colors.transparent,
                value: disableAnimations ? 0.72 : null,
                color: foregroundColor,
              ),
            ),
          ),
          label: widget.loadingLabel,
          // Alone, the spinner sits over the unseen label, which keeps the
          // button's height.
          placeholder: widget.loadingLabel == null ? widget.label : null,
          foregroundColor: foregroundColor,
        ),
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
        leading: widget.icon == null
            ? null
            : Icon(widget.icon, size: 18, color: foregroundColor),
        label: widget.label,
        foregroundColor: foregroundColor,
      ),
    };
  }
}

/// An optional leading widget and an optional `actionLabel` label, 8dp apart
/// (Compose's ButtonDefaults.IconSpacing).
class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    super.key,
    required this.leading,
    required this.label,
    required this.foregroundColor,
    this.placeholder,
  });

  final Widget? leading;
  final String? label;
  final Color foregroundColor;

  /// A label that only keeps its room, neither seen nor heard, under
  /// [leading].
  final String? placeholder;

  Widget _text(BuildContext context, String label) => Text(
    label,
    textAlign: TextAlign.center,
    style: context.m3eTypography.actionLabel.copyWith(color: foregroundColor),
  );

  @override
  Widget build(BuildContext context) {
    if (placeholder case final placeholder?) {
      return Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: false,
            maintainState: true,
            maintainAnimation: true,
            maintainSize: true,
            child: _text(context, placeholder),
          ),
          ?leading,
        ],
      );
    }
    final text = label == null ? null : _text(context, label!);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        ?leading,
        if (leading != null && text != null) const SizedBox(width: 8),
        if (text != null) Flexible(child: text),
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
