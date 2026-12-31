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

void main() {
  group('M3ELinearWavyProgressIndicator', () {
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
