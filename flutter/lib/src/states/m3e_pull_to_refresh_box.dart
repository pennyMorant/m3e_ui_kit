// Copyright 2020 The Android Open Source Project
// Copyright 2026 pennyMorant
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
//
// Ported to Dart, and modified, from androidx material3 1.5.0:
// pulltorefresh/PullToRefresh.kt.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/m3e_motion.dart';
import '../theme/m3e_springs.dart';

/// `spring()`'s defaults, which `Animatable.animateTo` uses: no bounce,
/// `StiffnessMedium`.
final SpringDescription _spring = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 1500,
);

/// `DragMultiplier`: the indicator moves half as far as the finger.
const double _dragMultiplier = 0.5;

/// `LoadingIndicatorDefaults.DeterminateIndicatorPolygons`: a circle that
/// becomes a soft burst. They are Flutter's defaults too, but given here
/// they are scaled on their own, as in Compose, rather than with the smaller
/// shapes of the endless animation.
final List<RoundedPolygon> _pullPolygons = [
  // MaterialShapes.circle, a rounded decagon, turned by half the angle
  // between two vertices to line them up with the burst's.
  RoundedPolygon.fromVertices([
    for (var i = 0; i < 10; i++)
      const Offset(0.5, 0.5) +
          Offset.fromDirection(
            (2 * i + 1) * math.pi / 10,
            0.5 / math.cos(math.pi / 10),
          ),
  ], rounding: const CornerRounding(radius: 0.5)),
  MaterialShapes.softBurst,
];

/// Pull to refresh, as Compose's `PullToRefreshBox`: dragging the list in
/// [child] down past its top pulls an indicator out from the top edge, and
/// letting go past [threshold] refreshes.
///
/// [M3EPullToRefreshBox.new] shows Compose's default indicator, a circle
/// with an arrow that becomes a spinner, and
/// [M3EPullToRefreshBox.loadingIndicator] the Expressive one, a
/// [LoadingIndicator] that takes shape as it is pulled.
///
/// As with [RefreshIndicator], [child] is or holds a vertical scrollable,
/// and a list too short to scroll needs [AlwaysScrollableScrollPhysics] to
/// be pulled. To refresh without a pull, from a button say, call
/// [M3EPullToRefreshBoxState.show] through a [GlobalKey].
///
/// Unlike in Compose, the refresh is a [Future]: the indicator stays until
/// it completes. A list with iOS's bouncing physics moves down with the
/// pull.
class M3EPullToRefreshBox extends StatefulWidget {
  /// Creates a box with the arrow and spinner.
  const M3EPullToRefreshBox({
    super.key,
    required this.onRefresh,
    this.enabled = true,
    this.threshold = 80,
    this.maxDistance = 80,
    this.edgeOffset = 0,
    this.containerColor,
    this.color,
    this.semanticsLabel,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    required this.child,
  }) : assert(threshold > 0),
       _loading = false;

  /// Creates a box with Material 3 Expressive's loading indicator,
  /// `PullToRefreshDefaults.LoadingIndicator`.
  const M3EPullToRefreshBox.loadingIndicator({
    super.key,
    required this.onRefresh,
    this.enabled = true,
    this.threshold = 80,
    this.maxDistance = 80,
    this.edgeOffset = 0,
    this.containerColor,
    this.color,
    this.semanticsLabel,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    required this.child,
  }) : assert(threshold > 0),
       _loading = true;

  final bool _loading;

  /// Loads the content again. The indicator shows until this completes.
  final RefreshCallback onRefresh;

  /// Whether pulling refreshes.
  final bool enabled;

  /// How far the indicator has to be pulled for a refresh. The finger moves
  /// twice as far.
  final double threshold;

  /// How far down the indicator's bottom edge rests while refreshing.
  final double maxDistance;

  /// Where the indicator comes out from, below the box's top: the height of
  /// an app bar that the list scrolls under, say.
  final double edgeOffset;

  /// The indicator's container. By default
  /// [ColorScheme.surfaceContainerHigh], and for the loading indicator
  /// [ColorScheme.primaryContainer].
  final Color? containerColor;

  /// The arrow and spinner, or the loading indicator's shape. By default
  /// [ColorScheme.onSurfaceVariant], and for the loading indicator
  /// [ColorScheme.onPrimaryContainer].
  final Color? color;

  /// What a screen reader calls the indicator. By default
  /// [MaterialLocalizations.refreshIndicatorSemanticLabel].
  final String? semanticsLabel;

  /// Which scrollables below pull. By default the nearest.
  final ScrollNotificationPredicate notificationPredicate;

  /// The content, with a scrollable.
  final Widget child;

  @override
  State<M3EPullToRefreshBox> createState() => M3EPullToRefreshBoxState();
}

/// The state of an [M3EPullToRefreshBox], to [show] its indicator from
/// elsewhere.
class M3EPullToRefreshBoxState extends State<M3EPullToRefreshBox>
    with SingleTickerProviderStateMixin {
  /// `PullToRefreshState.distanceFraction`: 0 hidden, 1 at the threshold.
  late final AnimationController _fraction = AnimationController.unbounded(
    vsync: this,
  );

  /// How far the finger has pulled past the top.
  double _pulled = 0;
  Future<void>? _refresh;

  /// Whether a refresh is running.
  bool get isRefreshing => _refresh != null;

  @override
  void didUpdateWidget(M3EPullToRefreshBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pulled > 0) {
      _pulled = 0;
      if (!isRefreshing) _animateTo(0);
    }
  }

  @override
  void dispose() {
    _fraction.dispose();
    super.dispose();
  }

  /// Shows the indicator and refreshes, as a pull does. While a refresh is
  /// running, it returns that one's future.
  Future<void> show() {
    final running = _refresh;
    if (running != null) return running;
    _pulled = 0;
    final done = Completer<void>();
    final refresh = done.future;
    setState(() {
      _refresh = refresh;
    });
    _animateTo(1);
    void finish() {
      if (!mounted) return;
      setState(() {
        _refresh = null;
      });
      _animateTo(0);
    }

    // An error reaches whoever awaits show(), or the zone after a pull, as
    // RefreshIndicator's does; the indicator goes either way.
    Future.sync(widget.onRefresh).then(
      (_) {
        finish();
        done.complete();
      },
      onError: (Object error, StackTrace stack) {
        finish();
        done.completeError(error, stack);
      },
    );
    return refresh;
  }

  void _animateTo(double target) {
    if (m3eReducedMotionOf(context)) {
      _fraction.stop();
      _fraction.value = target;
    } else {
      m3eAnimateSpring(_fraction, target, _spring);
    }
  }

  /// `calculateVerticalOffset`, over the threshold.
  double get _pulledFraction {
    final progress = _pulled * _dragMultiplier / widget.threshold;
    if (progress <= 1) return progress;
    final tension = math.min(progress - 1, 2);
    return 1 + tension - tension * tension / 4;
  }

  void _pull(double delta) {
    // Compose ignores a pull while the indicator is on its way.
    if (_fraction.isAnimating) return;
    final pulled = math.max(0.0, _pulled + delta);
    if (pulled == _pulled) return;
    _pulled = pulled;
    _fraction.value = _pulledFraction;
  }

  void _release() {
    if (_pulled == 0) return;
    final refresh = _pulled * _dragMultiplier > widget.threshold;
    _pulled = 0;
    if (refresh) {
      show();
    } else {
      _animateTo(0);
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (!widget.enabled ||
        isRefreshing ||
        !widget.notificationPredicate(notification)) {
      return false;
    }
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    // A reversed list is pulled at its end, which is at the top.
    final reversed = metrics.axisDirection == AxisDirection.up;
    final sign = reversed ? 1.0 : -1.0;
    switch (notification) {
      case OverscrollNotification(:final dragDetails, :final overscroll):
        // The list is at an end and has nowhere to go; at the top, that is
        // a pull.
        if (dragDetails != null && overscroll * sign > 0) {
          _pull(overscroll * sign);
        }
      case ScrollUpdateNotification(:final dragDetails, :final scrollDelta):
        if (dragDetails == null) {
          _release();
        } else {
          // A bouncing list scrolls past its top instead of overscrolling.
          final past = reversed
              ? metrics.pixels > metrics.maxScrollExtent
              : metrics.pixels < metrics.minScrollExtent;
          if (_pulled > 0 || past) _pull((scrollDelta ?? 0) * sign);
        }
      case ScrollEndNotification():
        _release();
      default:
    }
    return false;
  }

  /// Compose's pull uses the overscroll up, so the list doesn't stretch.
  bool _onOverscrollIndicator(OverscrollIndicatorNotification notification) {
    if (widget.enabled &&
        !isRefreshing &&
        notification.depth == 0 &&
        notification.leading) {
      notification.disallowIndicator();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      // The child has the box's size, as RefreshIndicator's does.
      fit: StackFit.passthrough,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: NotificationListener<OverscrollIndicatorNotification>(
            onNotification: _onOverscrollIndicator,
            child: widget.child,
          ),
        ),
        Positioned(
          top: widget.edgeOffset,
          left: 0,
          right: 0,
          child: IgnorePointer(
            // IndicatorBox clips at the top edge alone.
            child: ClipRect(
              clipper: const _TopClipper(),
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: 1,
                child: AnimatedBuilder(
                  animation: _fraction,
                  builder: (context, _) => _indicator(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _indicator(BuildContext context) {
    final fraction = _fraction.value;
    // Nothing to see, and nothing for a ticker or a screen reader.
    if (fraction <= 0 && !isRefreshing) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final loading = widget._loading;
    final size = loading ? 48.0 : 40.0;
    final Color container =
        widget.containerColor ??
        (loading ? scheme.primaryContainer : scheme.surfaceContainerHigh);
    final Color color =
        widget.color ??
        (loading ? scheme.onPrimaryContainer : scheme.onSurfaceVariant);
    final fade = M3ESpringCurve(M3EMotionScheme.of(context).defaultEffects);
    return Transform.translate(
      offset: Offset(0, fraction * widget.maxDistance - size),
      child: Semantics(
        container: true,
        label:
            widget.semanticsLabel ??
            MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: size,
            child: Material(
              color: container,
              // PullToRefreshDefaults.Elevation, Level2;
              // LoadingIndicatorElevation is Level0.
              elevation: loading ? 0 : 3,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: AnimatedSwitcher(
                duration: m3eReducedMotionOf(context)
                    ? Duration.zero
                    : fade.duration,
                switchInCurve: fade,
                switchOutCurve: fade.flipped,
                child: loading
                    ? _loadingIndicator(fraction, container, color)
                    : _arrowOrSpinner(fraction, color),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _loadingIndicator(double fraction, Color container, Color color) {
    if (isRefreshing) {
      return LoadingIndicator.contained(
        key: const ValueKey(true),
        containerColor: container,
        color: color,
      );
    }
    return Transform.rotate(
      key: const ValueKey(false),
      // Past the threshold it keeps turning.
      angle: -math.max(0.0, fraction - 1) * math.pi,
      child: LoadingIndicator.contained(
        value: fraction.clamp(0.0, 1.0),
        polygons: _pullPolygons,
        containerColor: container,
        color: color,
      ),
    );
  }

  Widget _arrowOrSpinner(double fraction, Color color) {
    if (isRefreshing) {
      return Center(
        key: const ValueKey(true),
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: color,
          backgroundColor: Colors.transparent,
          constraints: BoxConstraints.tight(const Size.square(16)),
          padding: EdgeInsets.zero,
        ),
      );
    }
    return Center(
      key: const ValueKey(false),
      child: M3ESpringTweenBuilder<double>(
        // MinAlpha until letting go would refresh, then MaxAlpha.
        tween: Tween(end: fraction >= 1 ? 1 : 0.3),
        spring: m3eReducedMotionOf(context)
            ? null
            : M3EMotionScheme.of(context).defaultEffects,
        builder: (context, alpha, _) => CustomPaint(
          size: const Size.square(16),
          painter: _ArrowPainter(
            fraction,
            color.withValues(alpha: alpha),
            MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    );
  }
}

/// Clips at the top edge and nowhere else.
class _TopClipper extends CustomClipper<Rect> {
  const _TopClipper();

  @override
  Rect getClip(Size size) => const Rect.fromLTRB(-1e6, 0, 1e6, 1e6);

  @override
  bool shouldReclip(_TopClipper oldClipper) => false;
}

/// `CircularArrowProgressIndicator`: an arc that grows with the pull, with
/// an arrow at its end.
class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.progress, this.color, this.devicePixelRatio);

  final double progress;
  final Color color;
  final double devicePixelRatio;

  static const double _stroke = 2.5;
  static const double _arcRadius = 5.5;
  static const double _arrowWidth = 10;
  static const double _arrowHeight = 5;

  @override
  void paint(Canvas canvas, Size size) {
    // ArrowValues: the first 40% of the pull shows nothing.
    final adjusted = math.max(math.min(1.0, progress) - 0.4, 0.0) * 5 / 3;
    final linear = (progress.abs() - 1).clamp(0.0, 2.0);
    final tension = linear - linear * linear / 4;
    final rotation = (-0.25 + 0.4 * adjusted + tension) * 0.5;
    final sweep = adjusted * 0.8;
    const turn = 2 * math.pi;

    final center = size.center(Offset.zero);
    const radius = _arcRadius + _stroke / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    canvas
      ..save()
      ..drawArc(
        Rect.fromCircle(center: center, radius: radius),
        rotation * turn,
        sweep * turn,
        false,
        paint,
      )
      ..translate(center.dx, center.dy)
      // Compose turns the arrow back by the stroke's width in pixels, taken
      // as degrees. (It also turns the whole by `rotation` taken as degrees,
      // which is less than one.)
      ..rotate(
        (rotation + sweep) * turn - _stroke * devicePixelRatio * math.pi / 180,
      )
      ..translate(-center.dx, -center.dy);
    final arrow = Path()
      ..lineTo(_arrowWidth * adjusted / 2, _arrowHeight * adjusted)
      ..lineTo(_arrowWidth * adjusted, 0);
    canvas
      ..drawPath(
        arrow.shift(
          Offset(
            radius + center.dx - _arrowWidth * adjusted / 2,
            center.dy - _stroke,
          ),
        ),
        paint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.devicePixelRatio != devicePixelRatio;
}
