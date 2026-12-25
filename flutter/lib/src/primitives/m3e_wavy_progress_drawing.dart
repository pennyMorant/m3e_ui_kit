/*
 * Copyright 2025 The Android Open Source Project
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Modified for m3e_ui_kit: a Dart port of internal/LinearWavyProgressModifiers.kt
 * and internal/CircularWavyProgressModifiers.kt from androidx.compose.material3
 * 1.5.0 (LinearProgressDrawingCache, drawStopIndicator,
 * CircularProgressDrawingCache, CircularShapes, drawCircularIndicator and the
 * wave offset animation of their modifier nodes), with the parts of
 * internal/ShapeUtil.kt (RoundedPolygon.toPath, Morph.toPath) they use. The
 * modifier nodes become CustomPainters that the widgets in
 * m3e_wavy_progress.dart repaint from their animations; the circle and star
 * come from material_ui's port of androidx.graphics.shapes (RoundedPolygon,
 * and Morph through MaterialShapeBorder).
 */

import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// The wave's travel, as the offset animation of Compose's wavy progress
/// modifier nodes keeps it (`updateOffsetAnimation`, `startOffsetAnimation`):
/// a fraction of one cycle, from 0 to 1, that grows by one every cycle of a
/// clock, and goes on from where it was when the cycle's length changes, as
/// Compose restarts the animation from the current offset.
///
/// The m3e_wavy_progress widgets hand it the seconds of a clock that runs
/// only while the wave may move. Not exported.
class M3EWaveOffset {
  double _base = 0;
  double _anchor = 0;
  int? _durationMs;

  /// The offset at [clockSeconds], for a cycle [durationMs] milliseconds
  /// long, or 0 when [durationMs] is null: with no speed or no wavelength,
  /// Compose snaps the offset to 0.
  double resolve(double clockSeconds, int? durationMs) {
    if (durationMs == null) {
      _base = 0;
      _anchor = clockSeconds;
      _durationMs = null;
      return 0;
    }
    final previous = _durationMs;
    if (previous != durationMs) {
      if (previous != null) _base = _at(clockSeconds, previous);
      _anchor = clockSeconds;
      _durationMs = durationMs;
    }
    return _at(clockSeconds, durationMs);
  }

  double _at(double clockSeconds, int durationMs) =>
      (_base + (clockSeconds - _anchor) * 1000 / durationMs) % 1;
}

/// The length of one cycle of the wave offset, in milliseconds, as Compose
/// computes it: `(wavelength / waveSpeed) * 1000 * cycles`, rounded and at
/// least `MinAnimationDuration` (50ms), or null when the wave does not move.
///
/// [cycles] is 1 for the linear indicators, whose offset is a fraction of a
/// wavelength, and the vertex count for the circular ones, whose offset is a
/// fraction of the whole turn.
int? m3eWaveOffsetDurationMs({
  required double wavelength,
  required double waveSpeed,
  int cycles = 1,
}) {
  if (!(waveSpeed > 0) || !(wavelength > 0) || cycles <= 0) return null;
  return math.max(
    _minAnimationDuration,
    (wavelength / waveSpeed * 1000 * cycles).round(),
  );
}

/// Compose's `MinAnimationDuration`: keeps the wave from asking for more than
/// it can draw.
const int _minAnimationDuration = 50;

/// A segment of [metric] from [start] to [stop], as Android's
/// `PathMeasure.getSegment`: the distances are clamped to the contour, and an
/// empty or reversed segment gives nothing (Android returns false and adds
/// nothing, where Flutter would leave a lone moveTo).
Path _segment(PathMetric? metric, double start, double stop) {
  if (metric == null) return Path();
  final from = math.max(0.0, start);
  final to = math.min(metric.length, stop);
  if (!(from < to)) return Path();
  return metric.extractPath(from, to);
}

/// The first contour of [path], measured as Compose's `PathMeasure.setPath`
/// measures it, or null when it has none.
PathMetric? _firstContour(Path path, {required bool forceClosed}) {
  final iterator = path.computeMetrics(forceClosed: forceClosed).iterator;
  return iterator.moveNext() ? iterator.current : null;
}

// ---------------------------------------------------------------- linear

/// Compose's `LinearProgressDrawingCache` (LinearWavyProgressModifiers.kt):
/// the full wave, built once for the indicator's size and kept, and the
/// track and progress paths cut from it for the current progress, amplitude
/// and wave offset.
///
/// Not exported: [M3ELinearWavyProgressPainter] draws with it.
class M3ELinearWavyProgressDrawingCache {
  double _currentWavelength = -1;
  double _currentAmplitude = -1;
  Size? _currentSize;
  List<double>? _currentProgressFractions;
  double _currentIndicatorTrackGapSize = 0;
  double _currentWaveOffset = -1;
  double _currentStrokeWidth = -1;
  StrokeCap _currentStrokeCap = StrokeCap.butt;
  double _currentTrackStrokeWidth = -1;
  StrokeCap _currentTrackStrokeCap = StrokeCap.butt;

  // The length the path measure holds over the width it spans: 1 for a flat
  // line, more for a wave. Segments are cut at distances scaled by it.
  double _progressPathScale = 1;

  PathMetric? _pathMeasure;

  /// The progress at its full length, in the maximum amplitude, two
  /// wavelengths longer than the indicator so that it can shift.
  Path fullProgressPath = Path();

  /// The track, as drawn: the parts of the line the progress leaves free,
  /// less the gaps.
  Path trackPathToDraw = Path();

  /// The progress, as drawn: one path for each pair of progress fractions.
  List<Path> progressPathsToDraw = const [];

  /// How far the stroke caps reach past the ends of the paths: half the
  /// wider stroke, or 0 with butt caps or an indicator taller than wide.
  double currentStrokeCapWidth = 0;

  /// Updates the paths for [size] and the given state, rebuilding the full
  /// wave only when its shape changed (Compose's `updatePaths`).
  ///
  /// [progressFractions] holds pairs of start and end fractions, one pair
  /// for each progress line: two values for the determinate indicator, four
  /// for the indeterminate one. [amplitude] is a fraction of the height,
  /// from 0 to 1, and [waveOffset] a fraction of a wavelength.
  void updatePaths({
    required Size size,
    required double wavelength,
    required List<double> progressFractions,
    required double amplitude,
    required double waveOffset,
    required double gapSize,
    required double strokeWidth,
    required StrokeCap strokeCap,
    required double trackStrokeWidth,
    required StrokeCap trackStrokeCap,
  }) {
    if (_currentProgressFractions == null ||
        _currentProgressFractions!.length != progressFractions.length) {
      _currentProgressFractions = List<double>.filled(
        progressFractions.length,
        0,
      );
      progressPathsToDraw = List<Path>.generate(
        progressFractions.length ~/ 2,
        (_) => Path(),
      );
    }
    final pathsUpdated = _updateFullPaths(
      size: size,
      wavelength: wavelength,
      amplitude: amplitude,
      gapSize: gapSize,
      strokeWidth: strokeWidth,
      strokeCap: strokeCap,
      trackStrokeWidth: trackStrokeWidth,
      trackStrokeCap: trackStrokeCap,
    );
    _updateDrawPaths(
      forceUpdate: pathsUpdated,
      progressFractions: progressFractions,
      amplitude: amplitude,
      waveOffset: waveOffset,
    );
  }

  bool _updateFullPaths({
    required Size size,
    required double wavelength,
    required double amplitude,
    required double gapSize,
    required double strokeWidth,
    required StrokeCap strokeCap,
    required double trackStrokeWidth,
    required StrokeCap trackStrokeCap,
  }) {
    if (_currentSize == size &&
        _currentWavelength == wavelength &&
        _currentStrokeWidth == strokeWidth &&
        _currentStrokeCap == strokeCap &&
        _currentTrackStrokeWidth == trackStrokeWidth &&
        _currentTrackStrokeCap == trackStrokeCap &&
        _currentIndicatorTrackGapSize == gapSize &&
        // Only an amplitude turning to or from zero changes the full path.
        ((_currentAmplitude != 0 && amplitude != 0) ||
            (_currentAmplitude == 0 && amplitude == 0))) {
      return false;
    }

    final height = size.height;
    final width = size.width;

    currentStrokeCapWidth =
        (strokeCap == StrokeCap.butt && trackStrokeCap == StrokeCap.butt) ||
            height > width
        ? 0
        : math.max(strokeWidth / 2, trackStrokeWidth / 2);

    final path = Path()..moveTo(0, 0);
    if (amplitude == 0) {
      // A flat line.
      path.lineTo(width, 0);
    } else {
      final halfWavelength = wavelength / 2;
      var anchorX = halfWavelength;
      const anchorY = 0.0;
      var controlX = halfWavelength / 2;
      // A wave as tall as the height allows, less the stroke, so that the
      // stroke is not cropped; drawing scales it down to the amplitude. A
      // quadratic peaks at half its control point's height.
      var controlY = height - strokeWidth;
      // Two wavelengths more than the width, for the wave to shift into.
      final widthWithExtraPhase = width + wavelength * 2;
      while (anchorX <= widthWithExtraPhase) {
        path.quadraticBezierTo(controlX, controlY, anchorX, anchorY);
        anchorX += halfWavelength;
        controlX += halfWavelength;
        controlY *= -1;
      }
    }
    fullProgressPath = path.shift(Offset(0, height / 2));

    _pathMeasure = _firstContour(fullProgressPath, forceClosed: false);
    final fullPathLength = _pathMeasure?.length ?? 0;
    _progressPathScale =
        fullPathLength / (fullProgressPath.getBounds().width + 0.00000001);

    // The amplitude is cached by _updateDrawPaths.
    _currentSize = size;
    _currentWavelength = wavelength;
    _currentStrokeWidth = strokeWidth;
    _currentStrokeCap = strokeCap;
    _currentTrackStrokeWidth = trackStrokeWidth;
    _currentTrackStrokeCap = trackStrokeCap;
    _currentIndicatorTrackGapSize = gapSize;
    return true;
  }

  void _updateDrawPaths({
    required bool forceUpdate,
    required List<double> progressFractions,
    required double amplitude,
    required double waveOffset,
  }) {
    final current = _currentProgressFractions!;
    if (!forceUpdate &&
        _listEquals(current, progressFractions) &&
        _currentAmplitude == amplitude &&
        _currentWaveOffset == waveOffset) {
      return;
    }
    final width = _currentSize!.width;
    final halfHeight = _currentSize!.height / 2;
    final cap = currentStrokeCapWidth;

    var adjustedTrackGapSize = _currentIndicatorTrackGapSize;
    // The progress shows only once there is room for its caps; the gap to
    // the track follows that.
    var activeIndicatorVisible = false;

    // The progress parts are cut from left to right, and the track parts
    // between them drawn from right to left.
    var nextEndTrackOffset = width - cap;
    final track = Path()..moveTo(nextEndTrackOffset, halfHeight);
    for (var i = 0; i < progressPathsToDraw.length; i++) {
      final startProgressFraction = progressFractions[i * 2];
      final endProgressFraction = progressFractions[i * 2 + 1];

      final barTail = startProgressFraction * width;
      final barHead = endProgressFraction * width;

      if (i == 0) {
        // Shorten the gap while the progress enters the track, keeping the
        // whole track until the head has room for its cap.
        adjustedTrackGapSize = barHead < cap
            ? 0
            : math.min(barHead - cap, _currentIndicatorTrackGapSize);
        activeIndicatorVisible = barHead >= cap;
      }
      // Leave room for the caps at both ends.
      final adjustedBarHead = _coerceIn(barHead, cap, width - cap);
      final adjustedBarTail = _coerceIn(barTail, cap, width - cap);

      var progressPath = Path();
      if ((endProgressFraction - startProgressFraction).abs() > 0) {
        // A flat line needs no shift.
        final waveShift = amplitude != 0
            ? waveOffset * _currentWavelength
            : 0.0;
        progressPath = _segment(
          _pathMeasure,
          (adjustedBarTail + waveShift) * _progressPathScale,
          (adjustedBarHead + waveShift) * _progressPathScale,
        );
        // Shift the segment back by the wave's shift, and flatten the full
        // amplitude it was cut from to the given one.
        final matrix = Matrix4.identity()
          ..translateByDouble(
            waveShift > 0 ? -waveShift : 0,
            (1 - amplitude) * halfHeight,
            0,
            1,
          );
        if (amplitude != 1) matrix.scaleByDouble(1, amplitude, 1, 1);
        progressPath = progressPath.transform(matrix.storage);
      }
      progressPathsToDraw[i] = progressPath;

      final adaptiveTrackSpacing = activeIndicatorVisible
          ? adjustedTrackGapSize + cap * 2
          : adjustedTrackGapSize;
      if (nextEndTrackOffset > adjustedBarHead + adaptiveTrackSpacing) {
        track.lineTo(
          math.max(cap, adjustedBarHead + adaptiveTrackSpacing),
          halfHeight,
        );
      }

      if (barHead > barTail) {
        nextEndTrackOffset = math.max(
          cap,
          adjustedBarTail - adaptiveTrackSpacing,
        );
        track.moveTo(nextEndTrackOffset, halfHeight);
      }
    }

    // The track left of the progress, if any.
    if (nextEndTrackOffset > cap) {
      track.lineTo(cap, halfHeight);
    }
    trackPathToDraw = track;

    current.setAll(0, progressFractions);
    _currentAmplitude = amplitude;
    _currentWaveOffset = waveOffset;
  }
}

/// Compose's `drawStopIndicator`: a dot at the end of the track that keeps
/// its size until the progress nears it, then shrinks away.
void _drawStopIndicator(
  Canvas canvas, {
  required double progressEnd,
  required Size size,
  required double maxStopIndicatorSize,
  required double horizontalInsets,
  required double trackStrokeWidth,
  required StrokeCap trackStrokeCap,
  required Color color,
}) {
  var stopIndicatorSize = math.min(trackStrokeWidth, maxStopIndicatorSize);
  // Inset the dot further when it is smaller than the track is thick.
  final indicatorXOffset = stopIndicatorSize == trackStrokeWidth
      ? 0.0
      : trackStrokeWidth / 4;

  var indicatorX = size.width - stopIndicatorSize - indicatorXOffset;
  final progressX = size.width * progressEnd + horizontalInsets;
  if (indicatorX <= progressX) {
    stopIndicatorSize = math.max(
      0.0,
      stopIndicatorSize - (progressX - indicatorX),
    );
    indicatorX = progressX;
  }

  if (stopIndicatorSize > 0) {
    final paint = Paint()..color = color;
    if (trackStrokeCap == StrokeCap.round) {
      canvas.drawCircle(
        Offset(indicatorX + stopIndicatorSize / 2, size.height / 2),
        stopIndicatorSize / 2,
        paint,
      );
    } else {
      canvas.drawRect(
        Rect.fromLTWH(
          indicatorX,
          (size.height - stopIndicatorSize) / 2,
          stopIndicatorSize,
          stopIndicatorSize,
        ),
        paint,
      );
    }
  }
}

/// Draws a wavy linear progress indicator as Compose's linear wavy progress
/// modifier nodes do (`DeterminateLinearWavyProgressNode`,
/// `IndeterminateLinearWavyProgressNode`): the track, the progress lines,
/// and for a determinate indicator the stop dot, all turned half a turn in
/// a right-to-left layout.
///
/// It reads [progressFractions], [amplitude] and [clockSeconds] when it
/// paints, and repaints when its `repaint` listenable notifies. Not exported.
class M3ELinearWavyProgressPainter extends CustomPainter {
  /// Creates the painter.
  M3ELinearWavyProgressPainter({
    required this.cache,
    required this.waveOffset,
    required this.progressFractions,
    required this.amplitude,
    required this.clockSeconds,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.strokeCap,
    required this.trackStrokeWidth,
    required this.trackStrokeCap,
    required this.gapSize,
    required this.stopSize,
    required this.wavelength,
    required this.waveSpeed,
    required this.textDirection,
    super.repaint,
  });

  /// The paths, kept from one paint to the next.
  final M3ELinearWavyProgressDrawingCache cache;

  /// The wave's travel.
  final M3EWaveOffset waveOffset;

  /// The progress lines' start and end fractions, in pairs.
  final List<double> Function() progressFractions;

  /// The current amplitude, from 0 to 1.
  final double Function() amplitude;

  /// The clock the wave travels by, in seconds.
  final double Function() clockSeconds;

  /// The progress lines' and the stop dot's color.
  final Color color;

  /// The track's color.
  final Color trackColor;

  /// The progress lines' stroke width.
  final double strokeWidth;

  /// The progress lines' stroke cap.
  final StrokeCap strokeCap;

  /// The track's stroke width.
  final double trackStrokeWidth;

  /// The track's stroke cap.
  final StrokeCap trackStrokeCap;

  /// The gap between a progress line and the track.
  final double gapSize;

  /// The stop dot's largest size, or null for none (the indeterminate
  /// indicator).
  final double? stopSize;

  /// The wave's length.
  final double wavelength;

  /// The wave's speed, in logical pixels per second.
  final double waveSpeed;

  /// Right-to-left turns the drawing half a turn.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final currentAmplitude = amplitude();
    final offset = waveOffset.resolve(
      clockSeconds(),
      m3eWaveOffsetDurationMs(wavelength: wavelength, waveSpeed: waveSpeed),
    );
    final fractions = progressFractions();
    cache.updatePaths(
      size: size,
      wavelength: wavelength,
      progressFractions: fractions,
      amplitude: currentAmplitude,
      waveOffset: currentAmplitude > 0 ? offset : 0,
      gapSize: gapSize,
      strokeWidth: strokeWidth,
      strokeCap: strokeCap,
      trackStrokeWidth: trackStrokeWidth,
      trackStrokeCap: trackStrokeCap,
    );

    canvas
      ..save()
      // Compose's clipToBounds.
      ..clipRect(Offset.zero & size);
    if (textDirection == TextDirection.rtl) {
      // Compose's rotate(180f) about the center.
      canvas
        ..translate(size.width, size.height)
        ..rotate(math.pi);
    }
    canvas.drawPath(
      cache.trackPathToDraw,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = trackStrokeWidth
        ..strokeCap = trackStrokeCap,
    );
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = strokeCap;
    for (final path in cache.progressPathsToDraw) {
      canvas.drawPath(path, progressPaint);
    }
    final stop = stopSize;
    if (stop != null) {
      _drawStopIndicator(
        canvas,
        progressEnd: fractions[1],
        size: size,
        maxStopIndicatorSize: stop,
        horizontalInsets: cache.currentStrokeCapWidth,
        trackStrokeWidth: trackStrokeWidth,
        trackStrokeCap: trackStrokeCap,
        color: color,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(M3ELinearWavyProgressPainter oldDelegate) =>
      cache != oldDelegate.cache ||
      waveOffset != oldDelegate.waveOffset ||
      progressFractions != oldDelegate.progressFractions ||
      amplitude != oldDelegate.amplitude ||
      clockSeconds != oldDelegate.clockSeconds ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      strokeWidth != oldDelegate.strokeWidth ||
      strokeCap != oldDelegate.strokeCap ||
      trackStrokeWidth != oldDelegate.trackStrokeWidth ||
      trackStrokeCap != oldDelegate.trackStrokeCap ||
      gapSize != oldDelegate.gapSize ||
      stopSize != oldDelegate.stopSize ||
      wavelength != oldDelegate.wavelength ||
      waveSpeed != oldDelegate.waveSpeed ||
      textDirection != oldDelegate.textDirection;
}

// -------------------------------------------------------------- circular

/// Compose's `MinCircularVertexCount`.
const int _minCircularVertexCount = 5;

/// The unit square the normalized shapes fit in.
const Rect _unitSquare = Rect.fromLTWH(0, 0, 1, 1);

/// How far inside 0 and 1 the morph is read. material_ui's lerp between two
/// [MaterialShapeBorder]s returns the end shapes themselves at 0 and 1,
/// whose outlines start elsewhere than the morph's; Compose keeps drawing
/// the morph once it has one, so this stays on it.
const double _morphEpsilon = 1e-6;

/// Compose's `CircularShapes` (CircularWavyProgressModifiers.kt): the circle
/// of the track and the star of the wavy progress, with as many vertices as
/// waves of the given wavelength fit around the indicator, and the morph
/// between them for amplitudes between 0 and 1.
///
/// Not exported: [M3ECircularWavyProgressPainter] draws with it.
class M3ECircularWavyShapes {
  Size? _currentSize;
  double _currentWavelength = -1;
  double _currentStrokeWidth = -1;
  MaterialShapeBorder? _track;
  MaterialShapeBorder? _activeIndicator;
  bool _morph = false;

  /// The vertex count of the current shapes, or -1 before the first
  /// [update].
  int currentVertexCount = -1;

  /// Updates the shapes for [size], [wavelength] and [strokeWidth]: the
  /// number of vertices is how many waves of [wavelength] fit around the
  /// circle the stroke runs along (`2πr / wavelength`), at least 5.
  ///
  /// [requiresMorph] asks for the morph from circle to star, which
  /// [getProgressPath] then draws every amplitude with.
  void update({
    required Size size,
    required double wavelength,
    required double strokeWidth,
    required bool requiresMorph,
  }) {
    assert(wavelength > 0, 'Wavelength should be greater than zero');
    if (size == _currentSize &&
        wavelength == _currentWavelength &&
        strokeWidth == _currentStrokeWidth) {
      if (requiresMorph) _morph = true;
      return;
    }
    final r = size.shortestSide / 2 - strokeWidth / 2;
    final numVertices = math.max(
      _minCircularVertexCount,
      (2 * math.pi * r / wavelength).round(),
    );
    if (numVertices != currentVertexCount) {
      // The track has as many vertices as the star, for a smoother morph.
      _track = MaterialShapeBorder(
        shape: RoundedPolygon.circle(numVertices: numVertices).normalized(),
      );
      _activeIndicator = MaterialShapeBorder(
        shape: RoundedPolygon.star(
          numVerticesPerRadius: numVertices,
          innerRadius: 0.75,
          rounding: const CornerRounding(radius: 0.35, smoothing: 0.4),
          innerRounding: const CornerRounding(radius: 0.5),
        ).normalized(),
      );
      // Compose would keep a morph between the old shapes; start afresh.
      _morph = false;
    }
    if (requiresMorph) _morph = true;
    _currentSize = size;
    _currentWavelength = wavelength;
    _currentStrokeWidth = strokeWidth;
    currentVertexCount = numVertices;
  }

  /// The track's circle in the unit square, starting at 12 o'clock.
  Path getTrackPath() =>
      _startAtTwelveOClock(_track!.getOuterPath(_unitSquare));

  /// The progress outline in the unit square at [amplitude], starting at 12
  /// o'clock: the morph when there is one, or else the star at amplitude 1
  /// and the circle at any other.
  Path getProgressPath(double amplitude) {
    final OutlinedBorder border;
    if (_morph) {
      border =
          ShapeBorder.lerp(
                _track,
                _activeIndicator,
                amplitude.clamp(_morphEpsilon, 1 - _morphEpsilon),
              )!
              as OutlinedBorder;
    } else {
      border = amplitude == 1 ? _activeIndicator! : _track!;
    }
    return _startAtTwelveOClock(border.getOuterPath(_unitSquare));
  }

  /// Turns [path] about the unit square's middle so that it starts at 12
  /// o'clock, as ShapeUtil.kt's `toPath` with its default `startAngle` of
  /// 270 degrees.
  static Path _startAtTwelveOClock(Path path) {
    final start = _firstContour(
      path,
      forceClosed: true,
    )?.getTangentForOffset(0)?.position;
    if (start == null) return path;
    const pivot = Offset(0.5, 0.5);
    final angle = math.atan2(start.dy - pivot.dy, start.dx - pivot.dx);
    final matrix = Matrix4.identity()
      ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
      ..rotateZ(3 * math.pi / 2 - angle)
      ..translateByDouble(-pivot.dx, -pivot.dy, 0, 1);
    return path.transform(matrix.storage);
  }
}

/// Compose's `CircularProgressDrawingCache` (CircularWavyProgressModifiers.kt):
/// the full progress and track outlines, scaled to the indicator, and the
/// parts of them drawn for the current progress and wave offset.
///
/// Not exported: [M3ECircularWavyProgressPainter] draws with it.
class M3ECircularWavyProgressDrawingCache {
  double _currentAmplitude = -1;
  double _currentWavelength = -1;
  Size? _currentSize;
  double _currentStartProgress = 0;
  double _currentEndProgress = 0;
  double _currentIndicatorTrackGapSize = 0;
  double _currentWaveOffset = -1;
  double _currentStrokeWidth = -1;
  StrokeCap _currentStrokeCap = StrokeCap.butt;
  double _currentTrackStrokeWidth = -1;
  StrokeCap _currentTrackStrokeCap = StrokeCap.butt;
  bool _currentProgressMotionEnabled = false;

  PathMetric? _progressPathMeasure;
  PathMetric? _trackPathMeasure;

  /// The length of one turn of the progress outline.
  double progressPathLength = 0;

  /// The length of the track's circle.
  double trackPathLength = 0;

  /// The progress outline in full, scaled and centred; twice round when the
  /// wave moves, so that a part of it can be cut at an offset.
  Path fullProgressPath = Path();

  /// The track's circle in full, scaled and centred.
  Path fullTrackPath = Path();

  /// The progress, as drawn.
  Path progressPathToDraw = Path();

  /// The track, as drawn.
  Path trackPathToDraw = Path();

  /// How far the stroke caps reach past the ends of the paths: half the
  /// wider stroke, or 0 with butt caps or an indicator taller than wide.
  double currentStrokeCapWidth = 0;

  /// Updates the paths for [size] and the given state (Compose's
  /// `updatePaths`), taking the outlines from [shapes].
  ///
  /// [enableProgressMotion] makes the progress outline go twice round, so
  /// that [waveOffset] (a fraction of a turn) can shift the part drawn and
  /// turn it back to its place.
  void updatePaths({
    required Size size,
    required M3ECircularWavyShapes shapes,
    required bool enableProgressMotion,
    required double startProgress,
    required double endProgress,
    required double amplitude,
    required double waveOffset,
    required double wavelength,
    required double gapSize,
    required double strokeWidth,
    required StrokeCap strokeCap,
    required double trackStrokeWidth,
    required StrokeCap trackStrokeCap,
  }) {
    final pathsUpdated = _updateFullPaths(
      size: size,
      shapes: shapes,
      enableProgressMotion: enableProgressMotion,
      amplitude: amplitude,
      wavelength: wavelength,
      gapSize: gapSize,
      strokeWidth: strokeWidth,
      strokeCap: strokeCap,
      trackStrokeWidth: trackStrokeWidth,
      trackStrokeCap: trackStrokeCap,
    );
    _updateDrawPaths(
      forceUpdate: pathsUpdated,
      startProgress: startProgress,
      endProgress: endProgress,
      waveOffset: waveOffset,
    );
  }

  bool _updateFullPaths({
    required Size size,
    required M3ECircularWavyShapes shapes,
    required bool enableProgressMotion,
    required double amplitude,
    required double wavelength,
    required double gapSize,
    required double strokeWidth,
    required StrokeCap strokeCap,
    required double trackStrokeWidth,
    required StrokeCap trackStrokeCap,
  }) {
    if (_currentSize == size &&
        _currentAmplitude == amplitude &&
        _currentWavelength == wavelength &&
        _currentStrokeWidth == strokeWidth &&
        _currentStrokeCap == strokeCap &&
        _currentTrackStrokeWidth == trackStrokeWidth &&
        _currentTrackStrokeCap == trackStrokeCap &&
        _currentIndicatorTrackGapSize == gapSize &&
        _currentProgressMotionEnabled == enableProgressMotion) {
      return false;
    }

    currentStrokeCapWidth =
        (strokeCap == StrokeCap.butt && trackStrokeCap == StrokeCap.butt) ||
            size.height > size.width
        ? 0
        : math.max(strokeWidth / 2, trackStrokeWidth / 2);

    final progress = _processPath(
      shapes.getProgressPath(amplitude),
      size,
      strokeWidth,
    );
    fullProgressPath = enableProgressMotion ? _repeated(progress) : progress;
    _progressPathMeasure = _firstContour(fullProgressPath, forceClosed: true);
    final measured = _progressPathMeasure?.length ?? 0;
    progressPathLength = enableProgressMotion ? measured / 2 : measured;

    fullTrackPath = _processPath(shapes.getTrackPath(), size, strokeWidth);
    _trackPathMeasure = _firstContour(fullTrackPath, forceClosed: true);
    trackPathLength = _trackPathMeasure?.length ?? 0;

    _currentSize = size;
    _currentAmplitude = amplitude;
    _currentWavelength = wavelength;
    _currentStrokeWidth = strokeWidth;
    _currentStrokeCap = strokeCap;
    _currentTrackStrokeWidth = trackStrokeWidth;
    _currentTrackStrokeCap = trackStrokeCap;
    _currentIndicatorTrackGapSize = gapSize;
    _currentProgressMotionEnabled = enableProgressMotion;
    return true;
  }

  /// Compose's `processPath`: scales the unit-square [path] to [size] less
  /// the stroke, and centres its bounds in [size].
  static Path _processPath(Path path, Size size, double strokeWidth) {
    final scaled = path.transform(
      Matrix4.diagonal3Values(
        size.width - strokeWidth,
        size.height - strokeWidth,
        1,
      ).storage,
    );
    return scaled.shift(size.center(Offset.zero) - scaled.getBounds().center);
  }

  /// The closed [loop] twice round in one contour, as ShapeUtil.kt's
  /// `pathFromCubics` with `repeatPath`.
  static Path _repeated(Path loop) {
    final metric = _firstContour(loop, forceClosed: true);
    if (metric == null) return loop;
    final once = metric.extractPath(0, metric.length);
    return Path()
      ..addPath(once, Offset.zero)
      ..extendWithPath(once, Offset.zero)
      ..close();
  }

  void _updateDrawPaths({
    required bool forceUpdate,
    required double startProgress,
    required double endProgress,
    required double waveOffset,
  }) {
    if (!forceUpdate &&
        _currentStartProgress == startProgress &&
        _currentEndProgress == endProgress &&
        _currentWaveOffset == waveOffset) {
      return;
    }

    final pStart = startProgress * progressPathLength;
    final pStop = endProgress * progressPathLength;

    final trackGapSize = math.min(pStop, _currentIndicatorTrackGapSize);
    final horizontalInsets = math.min(pStop, currentStrokeCapWidth);
    final trackSpacing = horizontalInsets * 2 + trackGapSize;

    if (_currentProgressMotionEnabled) {
      // Cut the part further round the twice-round outline, then turn it
      // back by as much, so that the wave moves under a still window.
      final coercedWaveOffset = _coerceIn(waveOffset, 0, 1);
      final startStopShift = coercedWaveOffset * progressPathLength;
      var progress = _segment(
        _progressPathMeasure,
        pStart + startStopShift,
        pStop + startStopShift,
      );
      final offsetAngle = coercedWaveOffset * 360 % 360;
      if (offsetAngle != 0) {
        final center = fullProgressPath.getBounds().center;
        final matrix = Matrix4.identity()
          ..translateByDouble(center.dx, center.dy, 0, 1)
          ..rotateZ(-offsetAngle * math.pi / 180)
          ..translateByDouble(-center.dx, -center.dy, 0, 1);
        progress = progress.transform(matrix.storage);
      }
      progressPathToDraw = progress;
    } else {
      progressPathToDraw = _segment(_progressPathMeasure, pStart, pStop);
    }
    trackPathToDraw = trackPathLength > 0
        ? _segment(
            _trackPathMeasure,
            endProgress * trackPathLength + trackSpacing,
            trackPathLength - trackSpacing,
          )
        : Path();

    _currentStartProgress = startProgress;
    _currentEndProgress = endProgress;
    _currentWaveOffset = waveOffset;
  }
}

/// Draws a wavy circular progress indicator as Compose's circular wavy
/// progress modifier nodes do (`DeterminateCircularWavyProgressNode`,
/// `IndeterminateCircularWavyProgressNode`, `drawCircularIndicator`): the
/// track's circle less the part done and the gaps, and the wavy progress
/// from 12 o'clock, clockwise; turned by [rotationDegrees] when that is
/// given (the indeterminate indicator). Neither mirrors in a right-to-left
/// layout, as in Compose.
///
/// It reads its function fields when it paints, and repaints when its
/// `repaint` listenable notifies. Not exported.
class M3ECircularWavyProgressPainter extends CustomPainter {
  /// Creates the painter.
  M3ECircularWavyProgressPainter({
    required this.shapes,
    required this.cache,
    required this.waveOffset,
    required this.progress,
    required this.amplitude,
    required this.requiresMorph,
    required this.clockSeconds,
    required this.rotationDegrees,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
    required this.strokeCap,
    required this.trackStrokeWidth,
    required this.trackStrokeCap,
    required this.gapSize,
    required this.wavelength,
    required this.waveSpeed,
    super.repaint,
  });

  /// The circle and the star, kept from one paint to the next.
  final M3ECircularWavyShapes shapes;

  /// The paths, kept from one paint to the next.
  final M3ECircularWavyProgressDrawingCache cache;

  /// The wave's travel.
  final M3EWaveOffset waveOffset;

  /// The fraction of the turn the progress covers, from 0 to 1.
  final double Function() progress;

  /// The current amplitude, from 0 to 1.
  final double Function() amplitude;

  /// Whether the progress is drawn along the morph from circle to star.
  final bool Function() requiresMorph;

  /// The clock the wave travels by, in seconds.
  final double Function() clockSeconds;

  /// The turn of the whole drawing, in degrees clockwise, or null for none
  /// (the determinate indicator).
  final double Function()? rotationDegrees;

  /// The progress's color; nothing is drawn for a transparent one.
  final Color color;

  /// The track's color; nothing is drawn for a transparent one.
  final Color trackColor;

  /// The progress's stroke width.
  final double strokeWidth;

  /// The progress's stroke cap.
  final StrokeCap strokeCap;

  /// The track's stroke width.
  final double trackStrokeWidth;

  /// The track's stroke cap.
  final StrokeCap trackStrokeCap;

  /// The gap between the progress and the track, at each end.
  final double gapSize;

  /// The preferred wavelength; the star rounds it to fit a whole number of
  /// waves.
  final double wavelength;

  /// The wave's speed, in logical pixels per second.
  final double waveSpeed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final indeterminate = rotationDegrees != null;
    final currentAmplitude = amplitude();
    // The determinate indicator keeps the twice-round outline whenever it
    // has a speed; the indeterminate one only while it has a wave.
    final enableMotion =
        waveSpeed > 0 && (!indeterminate || currentAmplitude > 0);

    shapes.update(
      size: size,
      wavelength: wavelength,
      strokeWidth: strokeWidth,
      requiresMorph: requiresMorph(),
    );
    final vertexCount = math.max(
      _minCircularVertexCount,
      shapes.currentVertexCount,
    );
    final offset = waveOffset.resolve(
      clockSeconds(),
      m3eWaveOffsetDurationMs(
        wavelength: wavelength,
        waveSpeed: waveSpeed,
        cycles: vertexCount,
      ),
    );
    cache.updatePaths(
      size: size,
      shapes: shapes,
      enableProgressMotion: enableMotion,
      startProgress: 0,
      endProgress: progress(),
      amplitude: currentAmplitude,
      waveOffset: enableMotion && currentAmplitude > 0 ? offset : 0,
      wavelength: wavelength,
      gapSize: gapSize,
      strokeWidth: strokeWidth,
      strokeCap: strokeCap,
      trackStrokeWidth: trackStrokeWidth,
      trackStrokeCap: trackStrokeCap,
    );

    final rotation = rotationDegrees?.call();
    if (rotation != null) {
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..rotate(rotation * math.pi / 180)
        ..translate(-size.width / 2, -size.height / 2);
    }
    if (trackColor.a != 0) {
      canvas.drawPath(
        cache.trackPathToDraw,
        Paint()
          ..color = trackColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = trackStrokeWidth
          ..strokeCap = trackStrokeCap,
      );
    }
    if (color.a != 0) {
      canvas.drawPath(
        cache.progressPathToDraw,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = strokeCap,
      );
    }
    if (rotation != null) canvas.restore();
  }

  @override
  bool shouldRepaint(M3ECircularWavyProgressPainter oldDelegate) =>
      shapes != oldDelegate.shapes ||
      cache != oldDelegate.cache ||
      waveOffset != oldDelegate.waveOffset ||
      progress != oldDelegate.progress ||
      amplitude != oldDelegate.amplitude ||
      requiresMorph != oldDelegate.requiresMorph ||
      clockSeconds != oldDelegate.clockSeconds ||
      rotationDegrees != oldDelegate.rotationDegrees ||
      color != oldDelegate.color ||
      trackColor != oldDelegate.trackColor ||
      strokeWidth != oldDelegate.strokeWidth ||
      strokeCap != oldDelegate.strokeCap ||
      trackStrokeWidth != oldDelegate.trackStrokeWidth ||
      trackStrokeCap != oldDelegate.trackStrokeCap ||
      gapSize != oldDelegate.gapSize ||
      wavelength != oldDelegate.wavelength ||
      waveSpeed != oldDelegate.waveSpeed;
}

/// Compose's `fastCoerceIn`.
double _coerceIn(double value, double min, double max) =>
    value < min ? min : (value > max ? max : value);

bool _listEquals(List<double> a, List<double> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
