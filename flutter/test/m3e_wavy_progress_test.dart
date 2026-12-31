// M3ELinearWavyProgressIndicator and M3ECircularWavyProgressIndicator against
// Compose's WavyProgressIndicator.kt: the drawing, the wave's travel, reduced
// motion, tickers and semantics.
//
// The indeterminate indicators animate forever, so nothing here settles;
// time moves by fixed pumps.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

const Cubic _easingEmphasizedAccelerate = Cubic(0.3, 0.0, 0.8, 0.15);

Widget _app(
  Widget child, {
  bool reduceMotion = false,
  bool tickers = true,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: Directionality(
      textDirection: direction,
      child: TickerMode(enabled: tickers, child: child!),
    ),
  ),
  home: Scaffold(body: Center(child: child)),
);

/// A canvas that keeps the calls made to it.
class _RecordingCanvas implements Canvas {
  final List<Invocation> calls = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    return null;
  }
}

Finder _paintOf(Type indicator) => find.descendant(
  of: find.byType(indicator),
  matching: find.byType(CustomPaint),
);

/// The calls the indicator's painter makes now, at its own size.
List<Invocation> _calls(WidgetTester tester, Type indicator) {
  final finder = _paintOf(indicator);
  final painter = tester.widget<CustomPaint>(finder).painter!;
  final canvas = _RecordingCanvas();
  painter.paint(canvas, tester.getSize(finder));
  return canvas.calls;
}

typedef _Stroke = ({Path path, Paint paint});

List<_Stroke> _strokes(List<Invocation> calls) => [
  for (final call in calls)
    if (call.memberName == #drawPath)
      (
        path: call.positionalArguments[0] as Path,
        paint: call.positionalArguments[1] as Paint,
      ),
];

/// [count] points along each contour of [path], from start to end.
List<Offset> _samples(Path path, [int count = 2000]) => [
  for (final metric in path.computeMetrics())
    for (var i = 0; i <= count; i++)
      metric.getTangentForOffset(metric.length * i / count)!.position,
];

/// The height of a wave of [samples] at [x], between the samples either side.
double _yAt(List<Offset> samples, double x) {
  for (var i = 1; i < samples.length; i++) {
    final a = samples[i - 1];
    final b = samples[i];
    if ((a.dx - x) * (b.dx - x) <= 0 && a.dx != b.dx) {
      return a.dy + (b.dy - a.dy) * (x - a.dx) / (b.dx - a.dx);
    }
  }
  throw StateError('no sample at $x');
}

/// How far a line along y = 5 waves: Compose's wave peaks at a fraction of
/// half of (height - stroke), 3 at the defaults.
double _waveHeight(Path path) =>
    _samples(path).map((p) => (p.dy - 5).abs()).reduce(math.max);

void _expectStrokePaint(Paint paint, Color color, {double width = 4}) {
  expect(paint.color, isSameColorAs(color));
  expect(paint.style, PaintingStyle.stroke);
  expect(paint.strokeWidth, width);
  expect(paint.strokeCap, StrokeCap.round);
}

void _expectPoint(Offset actual, Offset expected, {double epsilon = 0.5}) {
  expect(actual.dx, moreOrLessEquals(expected.dx, epsilon: epsilon));
  expect(actual.dy, moreOrLessEquals(expected.dy, epsilon: epsilon));
}

/// [point]'s direction from the circular indicator's middle, in degrees
/// clockwise from 3 o'clock, in -180..180.
double _angle(Offset point, {Offset center = const Offset(24, 24)}) =>
    math.atan2(point.dy - center.dy, point.dx - center.dx) * 180 / math.pi;

List<double> _radii(Path path, {Offset center = const Offset(24, 24)}) => [
  for (final p in _samples(path, 720)) (p - center).distance,
];

/// How far the circular progress waves: its largest radius less its least.
double _depth(Path path) {
  final radii = _radii(path);
  return radii.reduce(math.max) - radii.reduce(math.min);
}

void main() {
  group('M3ELinearWavyProgressIndicator', () {
    testWidgets('is 240 by 10, and as long as a width it is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.5)),
      );
      expect(
        tester.getSize(find.byType(M3ELinearWavyProgressIndicator)),
        const Size(240, 10),
      );
      await tester.pumpWidget(
        _app(
          const SizedBox(
            width: 320,
            child: M3ELinearWavyProgressIndicator(value: 0.5),
          ),
        ),
      );
      expect(_paintOf(M3ELinearWavyProgressIndicator), findsOneWidget);
      expect(
        tester.getSize(_paintOf(M3ELinearWavyProgressIndicator)),
        const Size(320, 10),
      );
      await tester.pumpWidget(
        _app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [M3ELinearWavyProgressIndicator(value: 0.5)],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(M3ELinearWavyProgressIndicator)),
        const Size(240, 10),
      );
    });

    testWidgets('draws the track, the wave and the stop dot at 50%', (
      tester,
    ) async {
      // Reduced motion holds the wave where it starts.
      await tester.pumpWidget(
        _app(
          const M3ELinearWavyProgressIndicator(value: 0.5),
          reduceMotion: true,
        ),
      );
      final calls = _calls(tester, M3ELinearWavyProgressIndicator);
      expect(calls.map((c) => c.memberName), [
        #save,
        #clipRect,
        #drawPath,
        #drawPath,
        #drawCircle,
        #restore,
      ]);
      expect(
        calls[1].positionalArguments[0],
        const Rect.fromLTWH(0, 0, 240, 10),
      );
      final [track, progress] = _strokes(calls);

      // The track runs back from the end, inset by the round cap (2), to
      // the head (120) plus the gap (4) and both caps (4).
      _expectStrokePaint(track.paint, _cs.secondaryContainer);
      final trackPoints = _samples(track.path);
      _expectPoint(trackPoints.first, const Offset(238, 5), epsilon: 1e-6);
      _expectPoint(trackPoints.last, const Offset(128, 5), epsilon: 1e-6);
      expect(track.path.computeMetrics().length, 1);

      // The progress runs from the start cap to the head, waving 3 either
      // side of the middle: half of the 10 high container less the stroke.
      _expectStrokePaint(progress.paint, _cs.primary);
      final points = _samples(progress.path);
      expect(points.first.dx, moreOrLessEquals(2, epsilon: 0.5));
      expect(points.last.dx, moreOrLessEquals(120, epsilon: 0.5));
      expect(_waveHeight(progress.path), moreOrLessEquals(3, epsilon: 0.02));

      // The stop dot: as wide as the track, at its end, in the progress's
      // color.
      final stop = calls[4].positionalArguments;
      expect(stop[0], const Offset(238, 5));
      expect(stop[1], 2);
      expect((stop[2] as Paint).color, isSameColorAs(_cs.primary));
    });

    testWidgets('is a flat line up to 10% and from 95%', (tester) async {
      for (final (value, head) in [(0.05, 12.0), (0.97, 232.8)]) {
        await tester.pumpWidget(
          _app(M3ELinearWavyProgressIndicator(value: value)),
        );
        await tester.pump();
        final progress = _strokes(
          _calls(tester, M3ELinearWavyProgressIndicator),
        )[1];
        final points = _samples(progress.path);
        expect(_waveHeight(progress.path), lessThan(1e-6));
        _expectPoint(points.first, const Offset(2, 5), epsilon: 1e-3);
        _expectPoint(points.last, Offset(head, 5), epsilon: 1e-3);
      }
    });

    testWidgets('turns half a turn in a right-to-left layout', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3ELinearWavyProgressIndicator(value: 0.5),
          direction: TextDirection.rtl,
        ),
      );
      final calls = _calls(tester, M3ELinearWavyProgressIndicator);
      expect(calls.map((c) => c.memberName).take(4), [
        #save,
        #clipRect,
        #translate,
        #rotate,
      ]);
      expect(calls[2].positionalArguments, [240.0, 10.0]);
      expect(calls[3].positionalArguments, [math.pi]);
    });

    testWidgets('jumps to its amplitude under reduced motion', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3ELinearWavyProgressIndicator(value: 0.05),
          reduceMotion: true,
        ),
      );
      await tester.pumpWidget(
        _app(
          const M3ELinearWavyProgressIndicator(value: 0.5),
          reduceMotion: true,
        ),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(
        _waveHeight(
          _strokes(_calls(tester, M3ELinearWavyProgressIndicator))[1].path,
        ),
        moreOrLessEquals(3, epsilon: 0.02),
      );
    });

    testWidgets('its wave travels a wavelength a second', (tester) async {
      List<Offset> wave() => _samples(
        _strokes(_calls(tester, M3ELinearWavyProgressIndicator))[1].path,
      );
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.5)),
      );
      await tester.pump();
      final start = wave();
      await tester.pump(const Duration(milliseconds: 500));
      final half = wave();
      await tester.pump(const Duration(milliseconds: 500));
      final whole = wave();
      for (final x in [10.0, 33.0, 61.0, 104.0]) {
        // Half a wavelength on: mirrored about the middle.
        expect(
          _yAt(half, x),
          moreOrLessEquals(10 - _yAt(start, x), epsilon: 0.05),
        );
        // A whole wavelength on: where it started.
        expect(_yAt(whole, x), moreOrLessEquals(_yAt(start, x), epsilon: 0.05));
      }
    });

    testWidgets('asks for no frames while nothing moves', (tester) async {
      // A flat line.
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.05)),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Reduced motion: the wave holds still.
      await tester.pumpWidget(
        _app(
          const M3ELinearWavyProgressIndicator(value: 0.5),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Tickers off, as in a hidden tab.
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.5), tickers: false),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);

      // And on again: the wave moves.
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.5)),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('clamps its value; NaN is 0', (tester) async {
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: double.nan)),
      );
      var progress = _strokes(
        _calls(tester, M3ELinearWavyProgressIndicator),
      )[1];
      expect(progress.path.computeMetrics(), isEmpty);
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 3)),
      );
      progress = _strokes(_calls(tester, M3ELinearWavyProgressIndicator))[1];
      expect(
        _samples(progress.path).last.dx,
        moreOrLessEquals(238, epsilon: 1e-3),
      );
    });

    group('indeterminate', () {
      List<Path> lines(WidgetTester tester) => [
        for (final stroke in _strokes(
          _calls(tester, M3ELinearWavyProgressIndicator),
        ).skip(1))
          stroke.path,
      ];

      // ProgressIndicator.kt's keyframes: each end of each line waits for
      // its delay, then crosses the track on EmphasizedAccelerate.
      double keyframe(double ms, double delay, double duration) =>
          _easingEmphasizedAccelerate.transform(
            ((ms - delay) / duration).clamp(0.0, 1.0),
          ) *
          240;

      void expectLine(Path path, double tail, double head) {
        final points = _samples(path);
        expect(points.first.dx, moreOrLessEquals(tail, epsilon: 0.5));
        expect(points.last.dx, moreOrLessEquals(head, epsilon: 0.5));
      }

      testWidgets('runs two lines along the track every 1750ms', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(const M3ELinearWavyProgressIndicator.indeterminate()),
        );
        await tester.pump();
        var calls = _calls(tester, M3ELinearWavyProgressIndicator);
        // Two lines, and no stop dot.
        expect(calls.map((c) => c.memberName), [
          #save,
          #clipRect,
          #drawPath,
          #drawPath,
          #drawPath,
          #restore,
        ]);
        // At the start, neither line has set off: the whole track.
        expect(lines(tester).every((p) => p.computeMetrics().isEmpty), isTrue);
        final track = _strokes(calls).first;
        _expectStrokePaint(track.paint, _cs.secondaryContainer);
        expect(_samples(track.path).last, const Offset(2, 5));

        // 500ms: the first line, from its tail (250ms late) to its head.
        await tester.pump(const Duration(milliseconds: 500));
        var [first, second] = lines(tester);
        final head500 = keyframe(500, 0, 1000);
        expectLine(first, keyframe(500, 250, 1000), head500);
        expect(second.computeMetrics(), isEmpty);
        calls = _calls(tester, M3ELinearWavyProgressIndicator);
        _expectStrokePaint(_strokes(calls)[1].paint, _cs.primary);
        final trackPoints = _samples(_strokes(calls).first.path);
        expect(trackPoints.first, const Offset(238, 5));
        expect(
          trackPoints.last.dx,
          moreOrLessEquals(head500 + 8, epsilon: 1e-3),
        );

        // 1125ms: the first line nears the end as the second sets off.
        await tester.pump(const Duration(milliseconds: 625));
        [first, second] = lines(tester);
        expectLine(first, keyframe(1125, 250, 1000), 238);
        expectLine(second, keyframe(1125, 900, 850), keyframe(1125, 650, 850));

        // A cycle on, as at 500ms.
        await tester.pump(const Duration(milliseconds: 1125));
        [first, second] = lines(tester);
        expectLine(first, keyframe(500, 250, 1000), head500);
        expect(second.computeMetrics(), isEmpty);
      });

      testWidgets('stops where tickers are off', (tester) async {
        await tester.pumpWidget(
          _app(
            const M3ELinearWavyProgressIndicator.indeterminate(),
            tickers: false,
          ),
        );
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    });

    group('semantics', () {
      testWidgets('reads as a progress bar, 10 taller each way', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            const M3ELinearWavyProgressIndicator(
              value: 0.42,
              semanticLabel: 'Downloading',
            ),
          ),
        );
        final node = tester.getSemantics(
          find.byType(M3ELinearWavyProgressIndicator),
        );
        final data = node.getSemanticsData();
        expect(data.role, SemanticsRole.progressBar);
        expect(data.value, '42%');
        expect(data.minValue, '0');
        expect(data.maxValue, '100');
        expect(data.label, 'Downloading');
        // IncreaseVerticalSemanticsBounds.
        expect(node.rect, const Rect.fromLTRB(0, -10, 240, 20));

        await tester.pumpWidget(
          _app(const M3ELinearWavyProgressIndicator(value: double.nan)),
        );
        expect(
          tester
              .getSemantics(find.byType(M3ELinearWavyProgressIndicator))
              .value,
          '0%',
        );
        await tester.pumpWidget(
          _app(const M3ELinearWavyProgressIndicator(value: 1.7)),
        );
        expect(
          tester
              .getSemantics(find.byType(M3ELinearWavyProgressIndicator))
              .value,
          '100%',
        );
        handle.dispose();
      });

      testWidgets('reads as busy when indeterminate', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            const M3ELinearWavyProgressIndicator.indeterminate(
              semanticLabel: 'Loading',
            ),
          ),
        );
        final data = tester
            .getSemantics(find.byType(M3ELinearWavyProgressIndicator))
            .getSemanticsData();
        expect(data.role, SemanticsRole.loadingSpinner);
        expect(data.value, isEmpty);
        expect(data.label, 'Loading');
        handle.dispose();
      });
    });

    testWidgets('switches between determinate and indeterminate', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.5)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator.indeterminate()),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        _calls(
          tester,
          M3ELinearWavyProgressIndicator,
        ).where((c) => c.memberName == #drawPath),
        hasLength(3),
      );
      expect(
        tester
            .getSemantics(find.byType(M3ELinearWavyProgressIndicator))
            .getSemanticsData()
            .role,
        SemanticsRole.loadingSpinner,
      );
      await tester.pumpWidget(
        _app(const M3ELinearWavyProgressIndicator(value: 0.3)),
      );
      expect(
        _calls(
          tester,
          M3ELinearWavyProgressIndicator,
        ).where((c) => c.memberName == #drawPath),
        hasLength(2),
      );
      handle.dispose();
    });
  });

  group('M3ECircularWavyProgressIndicator', () {
    testWidgets('draws the track round and the progress from 12 o\'clock, '
        'clockwise, with a gap at each end', (tester) async {
      // 5%: a flat, round progress, held still.
      await tester.pumpWidget(
        _app(
          const M3ECircularWavyProgressIndicator(value: 0.05),
          reduceMotion: true,
        ),
      );
      final calls = _calls(tester, M3ECircularWavyProgressIndicator);
      expect(calls.map((c) => c.memberName), [#drawPath, #drawPath]);
      final [track, progress] = _strokes(calls);
      _expectStrokePaint(track.paint, _cs.secondaryContainer);
      _expectStrokePaint(progress.paint, _cs.primary);

      // Both run round one circle about the middle, nearly as wide as the
      // indicator less the stroke.
      final radii = [..._radii(track.path), ..._radii(progress.path)];
      final radius = radii.reduce(math.max);
      expect(radius - radii.reduce(math.min), lessThan(0.05));
      expect(radius, inInclusiveRange(21, 22));

      final points = _samples(progress.path);
      expect(_angle(points.first), moreOrLessEquals(-90, epsilon: 0.5));
      expect(_angle(points[100]), greaterThan(-90));
      expect(_angle(points.last), moreOrLessEquals(-90 + 18, epsilon: 1));

      // The track leaves the gap (4) and both round caps (2 each) at each
      // end, measured along it.
      final gap = 8 / radius * 180 / math.pi;
      final trackPoints = _samples(track.path);
      expect(
        _angle(trackPoints.first),
        moreOrLessEquals(-90 + 18 + gap, epsilon: 1),
      );
      expect(_angle(trackPoints.last), moreOrLessEquals(-90 - gap, epsilon: 1));
    });

    testWidgets('waves as a star with a point for each 15 of its length', (
      tester,
    ) async {
      int peaks(Path path, Offset center) {
        final radii = _radii(path, center: center);
        var count = 0;
        for (var i = 0; i < radii.length; i++) {
          final before = radii[(i - 1) % radii.length];
          final after = radii[(i + 1) % radii.length];
          if (radii[i] > before && radii[i] >= after) count++;
        }
        return count;
      }

      // 2π·22/15 rounds to 9 points at 48 square with a 4 stroke.
      await tester.pumpWidget(
        _app(
          M3ECircularWavyProgressIndicator(value: 1, amplitude: (_) => 1),
          reduceMotion: true,
        ),
      );
      var progress = _strokes(_calls(tester, M3ECircularWavyProgressIndicator))
          .last;
      expect(peaks(progress.path, const Offset(24, 24)), 9);
      expect(_depth(progress.path), greaterThan(2));

      // 2π·46/15 rounds to 19 at 96 square.
      await tester.pumpWidget(
        _app(
          SizedBox.square(
            dimension: 96,
            child: M3ECircularWavyProgressIndicator(
              value: 1,
              amplitude: (_) => 1,
            ),
          ),
          reduceMotion: true,
        ),
      );
      progress = _strokes(_calls(tester, M3ECircularWavyProgressIndicator))
          .last;
      expect(peaks(progress.path, const Offset(48, 48)), 19);
    });

    testWidgets('jumps to the star under reduced motion', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3ECircularWavyProgressIndicator(value: 0.05),
          reduceMotion: true,
        ),
      );
      await tester.pumpWidget(
        _app(
          const M3ECircularWavyProgressIndicator(value: 0.6),
          reduceMotion: true,
        ),
      );
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(
        _depth(
          _strokes(_calls(tester, M3ECircularWavyProgressIndicator)).last.path,
        ),
        greaterThan(2),
      );
    });

    testWidgets('its wave travels round once in 9 waves\' time, from 12 '
        'o\'clock', (tester) async {
      List<Offset> wave() => _samples(
        _strokes(_calls(tester, M3ECircularWavyProgressIndicator)).last.path,
        360,
      );
      await tester.pumpWidget(
        _app(const M3ECircularWavyProgressIndicator(value: 0.6)),
      );
      await tester.pump();
      final start = wave();
      await tester.pump(const Duration(milliseconds: 4500));
      final half = wave();
      await tester.pump(const Duration(milliseconds: 4500));
      final whole = wave();
      // It always starts at 12 o'clock and ends 60% round.
      for (final points in [start, half, whole]) {
        expect(_angle(points.first), moreOrLessEquals(-90, epsilon: 1));
        expect(_angle(points.last), moreOrLessEquals(-90 + 216, epsilon: 2));
      }
      // Between, the wave has moved.
      var moved = 0.0;
      for (var i = 0; i < start.length; i++) {
        moved = math.max(moved, (half[i] - start[i]).distance);
      }
      expect(moved, greaterThan(0.5));
      // A whole turn of the offset on, it is back.
      for (var i = 0; i < start.length; i++) {
        _expectPoint(whole[i], start[i], epsilon: 0.05);
      }
    });

    testWidgets('asks for no frames while nothing moves', (tester) async {
      await tester.pumpWidget(
        _app(const M3ECircularWavyProgressIndicator(value: 0.05)),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(
        _app(
          const M3ECircularWavyProgressIndicator(value: 0.5),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(
        _app(
          const M3ECircularWavyProgressIndicator(value: 0.5),
          tickers: false,
        ),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(
        _app(const M3ECircularWavyProgressIndicator(value: 0.5)),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    group('indeterminate', () {
      testWidgets('stops where tickers are off', (tester) async {
        await tester.pumpWidget(
          _app(
            const M3ECircularWavyProgressIndicator.indeterminate(),
            tickers: false,
          ),
        );
        await tester.pump();
        expect(tester.binding.hasScheduledFrame, isFalse);
      });
    });

    group('semantics', () {
      testWidgets('reads as a progress bar', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            const M3ECircularWavyProgressIndicator(
              value: 0.256,
              semanticLabel: 'Syncing',
            ),
          ),
        );
        final node = tester.getSemantics(
          find.byType(M3ECircularWavyProgressIndicator),
        );
        final data = node.getSemanticsData();
        expect(data.role, SemanticsRole.progressBar);
        expect(data.value, '26%');
        expect(data.minValue, '0');
        expect(data.maxValue, '100');
        expect(data.label, 'Syncing');
        expect(node.rect, const Rect.fromLTWH(0, 0, 48, 48));
        handle.dispose();
      });

      testWidgets('reads as busy when indeterminate', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _app(
            const M3ECircularWavyProgressIndicator.indeterminate(
              semanticLabel: 'Loading',
            ),
          ),
        );
        final data = tester
            .getSemantics(find.byType(M3ECircularWavyProgressIndicator))
            .getSemanticsData();
        expect(data.role, SemanticsRole.loadingSpinner);
        expect(data.value, isEmpty);
        expect(data.label, 'Loading');
        handle.dispose();
      });
    });
  });

  testWidgets('meets the tap target and label guidelines', (tester) async {
    // Neither indicator is tappable, as in Compose; nothing here may claim
    // to be.
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            M3ELinearWavyProgressIndicator(value: 0.4),
            M3ELinearWavyProgressIndicator.indeterminate(),
            M3ECircularWavyProgressIndicator(value: 0.4),
            M3ECircularWavyProgressIndicator.indeterminate(),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  group('repaints only itself', () {
    late _Neighbour neighbour;

    Future<int> paintsOverTenFrames(
      WidgetTester tester,
      Widget indicator,
    ) async {
      neighbour = _Neighbour();
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(painter: neighbour, size: const Size(100, 100)),
              indicator,
            ],
          ),
        ),
      );
      await tester.pump();
      final before = neighbour.paints;
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      return neighbour.paints - before;
    }

    for (final (name, indicator) in [
      ('linear wave', const M3ELinearWavyProgressIndicator(value: 0.5)),
      (
        'linear indeterminate',
        const M3ELinearWavyProgressIndicator.indeterminate(),
      ),
      ('circular wave', const M3ECircularWavyProgressIndicator(value: 0.5)),
      (
        'circular indeterminate',
        const M3ECircularWavyProgressIndicator.indeterminate(),
      ),
    ]) {
      testWidgets(name, (tester) async {
        expect(await paintsOverTenFrames(tester, indicator), 0);
      });
    }
  });
}

/// Counts its paints: a stand-in for the page around an indicator.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}
