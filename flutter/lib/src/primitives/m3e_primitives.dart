import 'dart:math' as math;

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

/// Scalloped M3 Expressive badge for empty states, lock screens, and heroes.
class M3EScallopedBadge extends StatefulWidget {
  const M3EScallopedBadge({
    super.key,
    required this.size,
    required this.color,
    required this.child,
    this.petals = 12,
    this.pulseKey,
  });

  final double size;
  final Color color;
  final Widget child;
  final int petals;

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
    if (MediaQuery.disableAnimationsOf(context)) return;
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

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return SizedBox.square(
        dimension: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(widget.size),
              painter: _ScallopedCookiePainter(
                color: widget.color,
                petals: widget.petals,
              ),
            ),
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
              Transform.rotate(
                angle: cookieAngle,
                child: CustomPaint(
                  size: Size.square(widget.size),
                  painter: _ScallopedCookiePainter(
                    color: widget.color,
                    petals: widget.petals,
                  ),
                ),
              ),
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

class _ScallopedCookiePainter extends CustomPainter {
  const _ScallopedCookiePainter({required this.color, required this.petals});

  final Color color;
  final int petals;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final baseRadius = size.shortestSide * 0.445;
    final amplitude = size.shortestSide * 0.052;
    const steps = 144;

    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final r = baseRadius + amplitude * math.cos(petals * theta);
      final dx = center.dx + r * math.cos(theta);
      final dy = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(dx, dy);
      } else {
        path.lineTo(dx, dy);
      }
    }
    path.close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ScallopedCookiePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.petals != petals;
  }
}

/// M3 Expressive gapped linear progress indicator with end-cap stop dot.
class M3EGappedLinearProgress extends StatelessWidget {
  const M3EGappedLinearProgress({
    super.key,
    required this.value,
    required this.activeColor,
    required this.trackColor,
    this.stopDotColor,
    this.height = 8,
  });

  final double value;
  final Color activeColor;
  final Color trackColor;
  final Color? stopDotColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final target = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: target),
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 420),
        curve: M3EEasing.easeOutCubic,
        builder: (context, progress, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final totalWidth = constraints.maxWidth;
              if (!totalWidth.isFinite || totalWidth <= 0) {
                return SizedBox(height: height);
              }
              const gapWidth = 5.0;
              final dotSize = math.min(height * 0.65, 5.0);
              final activeWidth = progress > 0
                  ? math.max(height, totalWidth * progress)
                  : 0.0;
              final clampedActive = math.min(activeWidth, totalWidth);
              final hasRemainingTrack =
                  totalWidth - clampedActive > gapWidth + 4;
              final trackLeft = clampedActive > 0
                  ? clampedActive + gapWidth
                  : 0.0;
              final trackWidth = math.max(0.0, totalWidth - trackLeft);

              return SizedBox(
                height: height,
                width: totalWidth,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    if (clampedActive > 0)
                      Container(
                        width: clampedActive,
                        height: height,
                        decoration: BoxDecoration(
                          color: activeColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    if (hasRemainingTrack)
                      Positioned(
                        left: trackLeft,
                        child: Container(
                          width: trackWidth,
                          height: height,
                          decoration: BoxDecoration(
                            color: trackColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    if (progress < 0.98)
                      Positioned(
                        right: (height - dotSize) / 2,
                        child: Container(
                          width: dotSize,
                          height: dotSize,
                          decoration: BoxDecoration(
                            color: stopDotColor ?? activeColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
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
      );
    }

    if (MediaQuery.disableAnimationsOf(context)) return content;

    // Matches the KMP kit: the new value fades in and rises 12% over 220ms;
    // the old one only fades out, over 180ms.
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: M3ETokens.motionCurrencySwitchMs),
      reverseDuration: const Duration(
        milliseconds: M3ETokens.motionCurrencySwitchOutMs,
      ),
      switchInCurve: M3EEasing.easeOutCubic,
      switchOutCurve: M3EEasing.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: alignment,
        children: <Widget>[...previousChildren, ?currentChild],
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
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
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
