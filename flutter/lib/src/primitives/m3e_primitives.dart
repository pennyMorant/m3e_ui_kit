import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_tokens.g.dart';

/// Shared M3 Expressive connected & segmented shape helpers.
/// Broadcasts a monotonically increasing tick each time a top-level shell tab
/// becomes active, allowing sculptural badges inside that tab to play a subtle
/// spin-to-settle accent without rebuilding or resetting page state.
class M3ETabActivationScope extends InheritedWidget {
  const M3ETabActivationScope({
    super.key,
    required this.activationTick,
    required super.child,
  });

  final int activationTick;

  static int? maybeTickOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<M3ETabActivationScope>()
        ?.activationTick;
  }

  @override
  bool updateShouldNotify(covariant M3ETabActivationScope oldWidget) {
    return activationTick != oldWidget.activationTick;
  }
}

abstract final class M3EShape {
  static const double outer = 28;
  static const double inner = 6;
  static const double gap = 3;

  static const BorderRadius topConnected = BorderRadius.only(
    topLeft: Radius.circular(outer),
    topRight: Radius.circular(outer),
    bottomLeft: Radius.circular(inner),
    bottomRight: Radius.circular(inner),
  );

  static const BorderRadius bottomConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(outer),
    bottomRight: Radius.circular(outer),
  );

  static const BorderRadius bottomLeftConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(outer),
    bottomRight: Radius.circular(inner),
  );

  static const BorderRadius bottomRightConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(inner),
    bottomRight: Radius.circular(outer),
  );

  static const BorderRadius leftConnected = BorderRadius.only(
    topLeft: Radius.circular(outer),
    bottomLeft: Radius.circular(outer),
    topRight: Radius.circular(inner),
    bottomRight: Radius.circular(inner),
  );

  static const BorderRadius rightConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    bottomLeft: Radius.circular(inner),
    topRight: Radius.circular(outer),
    bottomRight: Radius.circular(outer),
  );

  static BorderRadius segmentedListRadius(int index, int count) {
    if (count <= 1) return BorderRadius.circular(24);
    if (index == 0) {
      return const BorderRadius.only(
        topLeft: Radius.circular(24),
        topRight: Radius.circular(24),
        bottomLeft: Radius.circular(inner),
        bottomRight: Radius.circular(inner),
      );
    }
    if (index == count - 1) {
      return const BorderRadius.only(
        topLeft: Radius.circular(inner),
        topRight: Radius.circular(inner),
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      );
    }
    return BorderRadius.circular(inner);
  }
}

/// M3 Expressive badge for empty states, lock screens, and heroes, in one of
/// Material's own [MaterialShapes] (a 12-sided cookie by default).
class M3EScallopedBadge extends StatefulWidget {
  const M3EScallopedBadge({
    super.key,
    required this.size,
    required this.color,
    required this.child,
    this.shape,
    this.pulseKey,
  });

  final double size;
  final Color color;
  final Widget child;

  /// The badge's outline, one of [MaterialShapes];
  /// [MaterialShapes.cookie12Sided] when null.
  final RoundedPolygon? shape;

  /// When this value changes, the scalloped silhouette performs a subtle
  /// M3 Expressive rotational settle while keeping [child] upright.
  final Object? pulseKey;

  @override
  State<M3EScallopedBadge> createState() => _M3EScallopedBadgeState();
}

class _M3EScallopedBadgeState extends State<M3EScallopedBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hasPlayedEntrance = false;
  int? _lastActivationTick;
  double _baseAngle = 0.0;
  double _spinDelta = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: 1.0,
    );
  }

  void _triggerSpin({double radians = math.pi / 2}) {
    if (m3eReducedMotionOf(context)) return;
    final currentProgress = M3EEasing.easeOutCubic.transform(_controller.value);
    _baseAngle = (_baseAngle + _spinDelta * currentProgress) % (math.pi * 2);
    _spinDelta = radians;
    _controller.forward(from: 0.0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = M3ETabActivationScope.maybeTickOf(context);
    if (!_hasPlayedEntrance) {
      _hasPlayedEntrance = true;
      _lastActivationTick = tick;
      _triggerSpin();
      return;
    }
    if (tick != null && tick != _lastActivationTick) {
      _lastActivationTick = tick;
      _triggerSpin();
    }
  }

  @override
  void didUpdateWidget(covariant M3EScallopedBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulseKey != null && widget.pulseKey != oldWidget.pulseKey) {
      _triggerSpin(radians: math.pi / 3);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _cookie() {
    return SizedBox.square(
      dimension: widget.size,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: widget.color,
          shape: MaterialShapeBorder(
            shape: widget.shape ?? MaterialShapes.cookie12Sided,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (m3eReducedMotionOf(context)) {
      return SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _cookie(),
            Padding(
              padding: EdgeInsets.all(widget.size * 0.16),
              child: widget.child,
            ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = M3EEasing.easeOutCubic.transform(_controller.value);
        final cookieAngle = _baseAngle + _spinDelta * t;
        return SizedBox.square(
          dimension: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(angle: cookieAngle, child: _cookie()),
              child!,
            ],
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.all(widget.size * 0.16),
        child: widget.child,
      ),
    );
  }
}

/// Determinate linear progress, drawn as Compose's Expressive
/// `LinearProgressIndicator` draws it (the KMP kit uses that one): a gap
/// between the active part and the track, round ends, and a stop dot at the
/// end of the track, [height] thick.
///
/// Flutter's [LinearProgressIndicator] ends the active part at exactly the
/// value; Compose's round caps reach half the height past it, so a small
/// value still shows a dot. Hence its own painter.
///
/// Changes in [value] animate with the spring Compose recommends for progress
/// (`ProgressIndicatorDefaults.ProgressAnimationSpec`), or jump when the
/// platform asks for reduced motion. Colors and [gap] default to Compose's:
/// primary, secondaryContainer and 4.
class M3EGappedLinearProgress extends StatefulWidget {
  const M3EGappedLinearProgress({
    super.key,
    required this.value,
    this.activeColor,
    this.trackColor,
    this.stopDotColor,
    this.height = 8,
    this.gap,
  });

  final double value;
  final Color? activeColor;
  final Color? trackColor;

  /// The stop dot at the end of the track; [activeColor] when null, as in
  /// Compose.
  final Color? stopDotColor;
  final double height;

  /// Space between the active part and the track; the indicator's 4 when
  /// null.
  final double? gap;

  @override
  State<M3EGappedLinearProgress> createState() =>
      _M3EGappedLinearProgressState();
}

/// Compose's `ProgressIndicatorDefaults.ProgressAnimationSpec`: no bounce,
/// `Spring.StiffnessVeryLow`, settling within 0.1% of the range.
final SpringDescription _progressSpring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 50,
  ratio: 1,
);
const Tolerance _progressTolerance = Tolerance(distance: 0.001);

class _M3EGappedLinearProgressState extends State<M3EGappedLinearProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController.unbounded(
    vsync: this,
    value: _target(widget.value),
  );

  static double _target(double value) =>
      value.isFinite ? value.clamp(0.0, 1.0) : 0.0;

  @override
  void didUpdateWidget(covariant M3EGappedLinearProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = _target(widget.value);
    if (target == _target(oldWidget.value)) return;
    if (m3eReducedMotionOf(context)) {
      _progress.value = target;
      return;
    }
    _progress.animateWith(
      SpringSimulation(
        _progressSpring,
        _progress.value,
        target,
        _progress.velocity,
        tolerance: _progressTolerance,
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = _target(widget.value);
    final scheme = Theme.of(context).colorScheme;
    final color = widget.activeColor ?? scheme.primary;
    final indicator = Semantics(
      role: SemanticsRole.progressBar,
      minValue: '0',
      maxValue: '100',
      value: '${(target * 100).round()}%',
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: CustomPaint(
          painter: _LinearProgressPainter(
            progress: _progress,
            color: color,
            trackColor: widget.trackColor ?? scheme.secondaryContainer,
            // Compose draws the stop indicator in the active part's colour.
            stopColor: widget.stopDotColor ?? color,
            gap: widget.gap ?? _trackGap,
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
    // With no width to fill (in a Row, say), take Compose's default width
    // instead of failing.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? indicator
          : SizedBox(width: _unboundedWidth, child: indicator),
    );
  }

  /// Compose's `LinearIndicatorWidth`.
  static const double _unboundedWidth = 240;

  /// Compose's `LinearIndicatorTrackGapSize`.
  static const double _trackGap = 4;
}

/// Compose's determinate `LinearProgressIndicator` drawing
/// (ProgressIndicator.kt: `drawLinearIndicator` and `drawStopIndicator`),
/// with `StrokeCap.Round`.
class _LinearProgressPainter extends CustomPainter {
  _LinearProgressPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.stopColor,
    required this.gap,
    required this.textDirection,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final Color trackColor;
  final Color stopColor;
  final double gap;
  final TextDirection textDirection;

  /// Compose's `LinearTrackStopIndicatorSize`.
  static const double _stopSize = 4;

  /// Compose's `StopIndicatorTrailingSpace`.
  static const double _maxStopOffset = 6;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final value = progress.value;
    final current = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    // Without room for the round caps, Compose falls back to butt caps.
    final roundCaps = size.height <= size.width;
    // The caps reach half the stroke into the gap from each side, so the
    // gap grows by the stroke width and shows as [gap].
    final gapFraction = (roundCaps ? gap + size.height : gap) / size.width;

    final trackStart = current + math.min(current, gapFraction);
    if (trackStart <= 1) {
      _drawLine(canvas, size, trackStart, 1, trackColor, roundCaps);
    }
    _drawLine(canvas, size, 0, current, color, roundCaps);
    _drawStop(canvas, size);
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    double start,
    double end,
    Color color,
    bool roundCaps,
  ) {
    final width = size.width;
    final y = size.height / 2;
    final ltr = textDirection == TextDirection.ltr;
    final barStart = (ltr ? start : 1 - end) * width;
    final barEnd = (ltr ? end : 1 - start) * width;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height;
    if (!roundCaps) {
      canvas.drawLine(Offset(barStart, y), Offset(barEnd, y), paint);
      return;
    }
    if ((end - start).abs() <= 0) return;
    final capOffset = size.height / 2;
    canvas.drawLine(
      Offset(barStart.clamp(capOffset, width - capOffset), y),
      Offset(barEnd.clamp(capOffset, width - capOffset), y),
      paint..strokeCap = StrokeCap.round,
    );
  }

  void _drawStop(Canvas canvas, Size size) {
    // The stop can't be bigger than the track.
    final stopSize = math.min(_stopSize, size.height);
    final stopOffset = math.min((size.height - stopSize) / 2, _maxStopOffset);
    final radius = stopSize / 2;
    final fromEnd = radius + stopOffset;
    canvas.drawCircle(
      Offset(
        textDirection == TextDirection.ltr ? size.width - fromEnd : fromEnd,
        size.height / 2,
      ),
      radius,
      Paint()..color = stopColor,
    );
  }

  @override
  bool shouldRepaint(_LinearProgressPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      stopColor != oldDelegate.stopColor ||
      gap != oldDelegate.gap ||
      textDirection != oldDelegate.textDirection;
}

/// Animated currency/metric display that subtly dims trailing decimal cents.
class M3ECurrencyText extends StatelessWidget {
  const M3ECurrencyText({
    super.key,
    required this.formatted,
    required this.style,
    required this.color,
    this.alignment = Alignment.centerLeft,
  });

  final String formatted;
  final TextStyle style;
  final Color color;
  final AlignmentGeometry alignment;

  static final RegExp _centsPattern = RegExp(r'([.,]\d{2})$');

  @override
  Widget build(BuildContext context) {
    final tabularStyle = style.copyWith(
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final match = _centsPattern.firstMatch(formatted);
    final Widget content;
    if (match == null) {
      content = Text(
        formatted,
        key: ValueKey<String>(formatted),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tabularStyle,
      );
    } else {
      final splitIndex = match.start;
      final whole = formatted.substring(0, splitIndex);
      final cents = formatted.substring(splitIndex);
      content = Text.rich(
        TextSpan(
          style: tabularStyle,
          children: [
            TextSpan(text: whole),
            TextSpan(
              text: cents,
              style: tabularStyle.copyWith(
                color: color.withValues(alpha: 0.54),
              ),
            ),
          ],
        ),
        key: ValueKey<String>(formatted),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    if (m3eReducedMotionOf(context)) {
      // The same box as the animated path, so the alignment still applies.
      return Stack(alignment: alignment, children: [content]);
    }

    // Matches the KMP kit: the new value fades in and rises 12% over 220ms;
    // the old one only fades out, over 180ms.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: M3ETokens.motionCurrencySwitchMs),
      reverseDuration: const Duration(
        milliseconds: M3ETokens.motionCurrencySwitchOutMs,
      ),
      switchInCurve: M3EEasing.easeOutCubic,
      // The outgoing child's animation runs from 1 back to 0, so its curve is
      // applied mirrored. Flipped, it gives Compose's fadeOut(EaseInCubic):
      // opacity 1 - easeIn(t).
      switchOutCurve: M3EEasing.easeInCubic.flipped,
      // As the KMP kit's SizeTransform(clip = false) { snap() }: the size
      // follows the new value at once, and the old one fades out over it at
      // its own size, unclipped, aligned the same way.
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: alignment,
        clipBehavior: Clip.none,
        children: <Widget>[
          for (final child in previousChildren)
            SizedBox.shrink(
              child: OverflowBox(
                alignment: alignment,
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: child,
              ),
            ),
          ?currentChild,
        ],
      ),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (child.key != content.key) return fade;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: content,
    );
  }
}

/// Full-page M3 Expressive skeleton shimmer placeholder.
class M3EPageSkeleton extends StatelessWidget {
  const M3EPageSkeleton({
    super.key,
    this.showHero = true,
    this.showBento = true,
    this.listItemCount = 3,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 32),
  });

  final bool showHero;
  final bool showBento;
  final int listItemCount;
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cardColor = Theme.of(context).cardTheme.color ?? cs.surfaceContainer;
    final fill = cs.surfaceContainerHighest.withValues(alpha: 0.72);

    final children = <Widget>[
      if (showHero) ...[
        Container(
          height: 152,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: M3EShape.topConnected,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _M3ESkeletonBar(width: 112, height: 22, color: fill),
              const SizedBox(height: 16),
              _M3ESkeletonBar(width: 164, height: 34, color: fill),
              const Spacer(),
              _M3ESkeletonBar(width: double.infinity, height: 8, color: fill),
            ],
          ),
        ),
        const SizedBox(height: M3EShape.gap),
        Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: M3EShape.bottomConnected,
          ),
          child: Row(
            children: [
              _M3ESkeletonBar(width: 30, height: 30, color: fill),
              const SizedBox(width: 12),
              _M3ESkeletonBar(width: 132, height: 14, color: fill),
              const Spacer(),
              _M3ESkeletonBar(width: 68, height: 14, color: fill),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      if (showBento) ...[
        SizedBox(
          height: 144,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: M3EShape.leftConnected,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _M3ESkeletonBar(width: 84, height: 14, color: fill),
                      const Spacer(),
                      _M3ESkeletonBar(width: 96, height: 24, color: fill),
                      const SizedBox(height: 10),
                      _M3ESkeletonBar(
                        width: double.infinity,
                        height: 6,
                        color: fill,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: M3EShape.gap),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: M3EShape.rightConnected,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _M3ESkeletonBar(width: 84, height: 14, color: fill),
                      const Spacer(),
                      _M3ESkeletonBar(width: 96, height: 24, color: fill),
                      const SizedBox(height: 10),
                      _M3ESkeletonBar(
                        width: double.infinity,
                        height: 6,
                        color: fill,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
      for (var i = 0; i < listItemCount; i++) ...[
        if (i > 0) const SizedBox(height: M3EShape.gap),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: M3EShape.segmentedListRadius(i, listItemCount),
          ),
          child: Row(
            children: [
              _M3ESkeletonBar(width: 38, height: 38, color: fill),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _M3ESkeletonBar(width: 112, height: 14, color: fill),
                    const SizedBox(height: 7),
                    _M3ESkeletonBar(width: 152, height: 11, color: fill),
                  ],
                ),
              ),
              _M3ESkeletonBar(width: 58, height: 14, color: fill),
            ],
          ),
        ),
      ],
    ];

    if (!scrollable) {
      return _M3EPulseShimmer(
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
    }

    return _M3EPulseShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: padding,
        children: children,
      ),
    );
  }
}

class _M3EPulseShimmer extends StatefulWidget {
  const _M3EPulseShimmer({required this.child});

  final Widget child;

  @override
  State<_M3EPulseShimmer> createState() => _M3EPulseShimmerState();
}

class _M3EPulseShimmerState extends State<_M3EPulseShimmer>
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Under reduced motion the pulse holds still, and asks for no frames.
    if (m3eReducedMotionOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (m3eReducedMotionOf(context)) {
      return Opacity(opacity: _stillOpacity, child: widget.child);
    }
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}

class _M3ESkeletonBar extends StatelessWidget {
  const _M3ESkeletonBar({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}
