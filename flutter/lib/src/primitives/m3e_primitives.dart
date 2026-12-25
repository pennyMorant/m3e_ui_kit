import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_radius.dart';
import '../theme/m3e_tokens.g.dart';
import 'm3e_badge_pop.dart';

/// Broadcasts a monotonically increasing tick each time a top-level shell tab
/// becomes active, as the KMP kit's `LocalM3ETabActivationTick`, so badges
/// inside that tab can play their pop without rebuilding or resetting page
/// state. 0 until the tab is first switched to.
class M3ETabActivationScope extends InheritedWidget {
  /// Creates a scope that gives [activationTick] to [child] and its
  /// descendants.
  const M3ETabActivationScope({
    super.key,
    required this.activationTick,
    required super.child,
  });

  /// How many times the tab has been switched to; 0 until the first time.
  final int activationTick;

  /// The [activationTick] of the closest enclosing scope, or null outside
  /// one.
  ///
  /// [context] then rebuilds whenever that tick changes.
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

/// Corners for surfaces joined into one group: [outer] on the group's own
/// corners, [inner] where two of them meet, [gap] between them. A Flutter
/// helper; the KMP kit has none.
abstract final class M3EShape {
  /// The radius of the group's own corners, in logical pixels: 28.
  static const double outer = 28;

  /// The radius where two surfaces of the group meet, in logical pixels: 6.
  static const double inner = 6;

  /// The space between two surfaces of the group, in logical pixels: 3.
  static const double gap = 3;

  /// The top surface of a column: [outer] on top, [inner] below.
  static const BorderRadius topConnected = BorderRadius.only(
    topLeft: Radius.circular(outer),
    topRight: Radius.circular(outer),
    bottomLeft: Radius.circular(inner),
    bottomRight: Radius.circular(inner),
  );

  /// The bottom surface of a column: [inner] on top, [outer] below.
  static const BorderRadius bottomConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(outer),
    bottomRight: Radius.circular(outer),
  );

  /// The left surface of a group's bottom row: [outer] at its bottom-left
  /// corner, [inner] at the other three.
  static const BorderRadius bottomLeftConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(outer),
    bottomRight: Radius.circular(inner),
  );

  /// The right surface of a group's bottom row: [outer] at its bottom-right
  /// corner, [inner] at the other three.
  static const BorderRadius bottomRightConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    topRight: Radius.circular(inner),
    bottomLeft: Radius.circular(inner),
    bottomRight: Radius.circular(outer),
  );

  /// The left surface of a row: [outer] on the left, [inner] on the right.
  static const BorderRadius leftConnected = BorderRadius.only(
    topLeft: Radius.circular(outer),
    bottomLeft: Radius.circular(outer),
    topRight: Radius.circular(inner),
    bottomRight: Radius.circular(inner),
  );

  /// The right surface of a row: [inner] on the left, [outer] on the right.
  static const BorderRadius rightConnected = BorderRadius.only(
    topLeft: Radius.circular(inner),
    bottomLeft: Radius.circular(inner),
    topRight: Radius.circular(outer),
    bottomRight: Radius.circular(outer),
  );

  /// The corners `M3ESegmentedCardList` gives the item at [index] of
  /// [count] with its default [outer] radius: rounded only on the list's
  /// own corners, square between items.
  static BorderRadius segmentedListRadius(int index, int count) {
    const round = Radius.circular(outer);
    return BorderRadius.vertical(
      top: index == 0 ? round : Radius.zero,
      bottom: index == count - 1 ? round : Radius.zero,
    );
  }
}

/// M3 Expressive icon badge in one of Material's own [MaterialShapes] (a
/// 12-sided cookie by default), as the KMP kit's `M3EScallopedBadge`: 44dp,
/// primaryContainer, with an onPrimaryContainer icon 0.46 of its size.
///
/// The whole badge pops (scales up from 0.86 and turns upright from a 10°
/// tilt, on KMP's springs) whenever the tab of an `M3ESpringSlideTabStack` it is
/// in becomes the current one again, and when it appears in a tab that has
/// already been switched to. Under reduced motion it holds still.
class M3EScallopedBadge extends StatelessWidget {
  /// Creates a badge around [child], usually an [Icon].
  const M3EScallopedBadge({
    super.key,
    this.size = 44,
    this.color,
    this.contentColor,
    required this.child,
    this.shape,
    this.pulseKey,
  });

  /// The badge's width and height, in logical pixels. Defaults to 44.
  final double size;

  /// The badge's fill; the scheme's primaryContainer when null.
  final Color? color;

  /// The default color of an [Icon] [child]; the scheme's onPrimaryContainer
  /// when null.
  final Color? contentColor;

  /// Centred in the badge. An [Icon] takes [contentColor] and 0.46 of [size]
  /// unless it sets its own.
  final Widget child;

  /// The badge's outline, one of [MaterialShapes];
  /// [MaterialShapes.cookie12Sided] when null.
  final RoundedPolygon? shape;

  /// When this value changes, the badge plays its pop again (Flutter only).
  final Object? pulseKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return M3EBadgePop(
      pulseKey: pulseKey,
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: color ?? cs.primaryContainer,
            shape: MaterialShapeBorder(
              shape: shape ?? MaterialShapes.cookie12Sided,
            ),
          ),
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                size: size * 0.46,
                color: contentColor ?? cs.onPrimaryContainer,
              ),
              child: child,
            ),
          ),
        ),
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
  /// Creates a determinate linear progress indicator at [value].
  const M3EGappedLinearProgress({
    super.key,
    required this.value,
    this.activeColor,
    this.trackColor,
    this.stopDotColor,
    this.height = 8,
    this.gap,
  });

  /// The progress, from 0 to 1.
  ///
  /// A value outside that range is clamped to it, and a value that is not
  /// finite shows as 0. Screen readers read it as a percentage.
  final double value;

  /// The active part's color; the scheme's primary when null.
  final Color? activeColor;

  /// The track's color; the scheme's secondaryContainer when null.
  final Color? trackColor;

  /// The stop dot at the end of the track; [activeColor] when null, as in
  /// Compose.
  final Color? stopDotColor;

  /// The indicator's thickness, in logical pixels. Defaults to 8.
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

// Ported from androidx.compose.material3 ProgressIndicator.kt
// (`drawLinearIndicator`, `drawStopIndicator`), Copyright 2022 The Android
// Open Source Project, licensed under the Apache License, Version 2.0.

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
///
/// What it dims is any two-digit fraction at the very end of [formatted]: a
/// `.` or `,` followed by exactly two digits and nothing after them
/// (`$4,820.50` dims `.50`, `1.234,00` dims `,00`; `12.5`, `3.141` and
/// `10.00%` dim nothing). It draws them in [color] at 69% alpha, the lowest
/// at which they still pass WCAG AA where the kits draw them, across the
/// kits' golden seeds in light and dark: 4.5:1 for `onSurface` on
/// `tintedCardColor`, and 3:1 (large text) for `onHeroSurface` on
/// `heroSurface`.
///
/// Set [dimCents] false where the dimmed digits would fall below WCAG AA,
/// as the KMP kit does for its bar chart's readout (16sp `primary` on the
/// card).
///
/// A value that does not fit its width is scaled down to fit, instead of
/// having digits cut off: at large text scales an ellipsized amount
/// (`$1,9…`) reads as a different number. A value that fits keeps the
/// style's size. The KMP kit does the same with `TextAutoSize`.
class M3ECurrencyText extends StatelessWidget {
  /// Creates a display of [formatted] in [style] and [color].
  const M3ECurrencyText({
    super.key,
    required this.formatted,
    required this.style,
    required this.color,
    this.alignment = AlignmentDirectional.centerStart,
    this.dimCents = true,
  });

  /// The value as shown, already formatted, on one line.
  ///
  /// When it changes, the new value fades in as it rises into place and the
  /// old one fades out, unless the platform asks for reduced motion.
  final String formatted;

  /// The text style. Its color is replaced by [color], and its digits are
  /// tabular, so they keep their width as the value changes.
  final TextStyle style;

  /// The text's color; dimmed cents take it at 69% alpha.
  final Color color;

  /// Where the value sits in the space it is given: at the start side by
  /// default, as the KMP kit's `Alignment.CenterStart`, so on the right in
  /// a right-to-left layout.
  final AlignmentGeometry alignment;

  /// Whether a two-digit fraction that ends [formatted] is dimmed.
  final bool dimCents;

  static final RegExp _centsPattern = RegExp(r'([.,]\d{2})$');

  /// The alpha the cents are drawn at, the same in both kits.
  static const double _centsAlpha = 0.69;

  @override
  Widget build(BuildContext context) {
    final tabularStyle = style.copyWith(
      color: color,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );
    final match = dimCents ? _centsPattern.firstMatch(formatted) : null;
    final Widget text;
    if (match == null) {
      text = Text(
        formatted,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tabularStyle,
      );
    } else {
      final splitIndex = match.start;
      final whole = formatted.substring(0, splitIndex);
      final cents = formatted.substring(splitIndex);
      text = Text.rich(
        TextSpan(
          style: tabularStyle,
          children: [
            TextSpan(text: whole),
            TextSpan(
              text: cents,
              style: tabularStyle.copyWith(
                color: color.withValues(alpha: _centsAlpha),
              ),
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    // FittedBox lays the text out at its full width and scales it down only
    // when that is wider than the space it gets.
    final content = FittedBox(
      key: ValueKey<String>(formatted),
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: text,
    );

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

/// Full-page M3 Expressive pulse skeleton, as the KMP kit's
/// `M3EPageSkeleton`: a hero card (148dp), a row of two metric tiles (92dp,
/// 12dp apart) and two list items (68dp), 14dp apart, in surfaceContainerHigh
/// with the kit's card and tile corners, pulsing together.
///
/// [showHero], [showBento] and [listItemCount] (Flutter only) leave parts out
/// or change the number of list items.
///
/// When [scrollable] (the default) it fills its parent as KMP's does, and
/// cuts off what does not fit; it never scrolls. Set it to false to place
/// the skeleton in a scrolling parent, where it takes its content's height.
class M3EPageSkeleton extends StatelessWidget {
  /// Creates a page skeleton.
  const M3EPageSkeleton({
    super.key,
    this.showHero = true,
    this.showBento = true,
    this.listItemCount = 2,
    this.scrollable = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });

  /// Whether the hero card shows. Defaults to true.
  final bool showHero;

  /// Whether the row of two metric tiles shows. Defaults to true.
  final bool showBento;

  /// How many list items show. Defaults to 2.
  final int listItemCount;

  /// Whether the skeleton fills its parent (true, the default) or takes its
  /// content's height (false). It never scrolls.
  final bool scrollable;

  /// The space around the parts. Defaults to 16 logical pixels at the sides
  /// and 12 at the top and bottom.
  final EdgeInsetsGeometry padding;

  /// KMP's spacing between the parts.
  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[
      if (showHero) _M3EPulseBox(height: 148, radius: M3ERadius.card),
      if (showBento)
        Row(
          children: [
            Expanded(child: _M3EPulseBox(height: 92, radius: M3ERadius.card)),
            const SizedBox(width: 12),
            Expanded(child: _M3EPulseBox(height: 92, radius: M3ERadius.card)),
          ],
        ),
      for (var i = 0; i < listItemCount; i++)
        _M3EPulseBox(height: 68, radius: M3ERadius.tile),
    ];
    final children = <Widget>[
      for (var i = 0; i < parts.length; i++) ...[
        if (i > 0) const SizedBox(height: _gap),
        parts[i],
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

/// The KMP kit's `M3EPulseBox`, without its own pulse: the skeleton pulses
/// all its boxes together, as KMP's boxes (each with a pulse started on the
/// same frame) do.
class _M3EPulseBox extends StatelessWidget {
  const _M3EPulseBox({required this.height, required this.radius});

  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(radius),
        ),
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

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // As KMP's rememberPulseAlpha: still under reduced motion, and where
    // tickers are off, as in a tab of M3ESpringSlideTabStack that is not showing
    // (KMP: LocalM3ETabActive false). It then asks for no frames, and
    // starts again from 0.55, as KMP's new transition does.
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
