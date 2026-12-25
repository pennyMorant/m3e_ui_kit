// M3EAnimatedRingProgress against the KMP kit's (kmp/m3e-uikit/.../
// primitives/M3EProgress.kt), which is Compose's determinate
// CircularProgressIndicator at 158dp with a 26dp stroke: the arcs Compose
// draws (ProgressIndicator.kt), its progress spring, reduced motion,
// semantics, and that the animation repaints only the ring.

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget child, {
  bool disableAnimations = false,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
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

/// A drawn arc or circle: its rect, angles in degrees (a circle sweeps 360),
/// and paint.
typedef _Arc = ({Rect rect, double start, double sweep, Paint paint});

/// What the ring's painter draws now, at its own size.
List<_Arc> _paintedArcs(WidgetTester tester) {
  final paint = find.descendant(
    of: find.byType(M3EAnimatedRingProgress),
    matching: find.byType(CustomPaint),
  );
  final painter = tester.widget<CustomPaint>(paint).painter!;
  final canvas = _RecordingCanvas();
  painter.paint(canvas, tester.getSize(paint));
  double degrees(double radians) => radians * 180 / math.pi;
  return [
    for (final call in canvas.calls)
      if (call.memberName == #drawArc)
        (
          rect: call.positionalArguments[0] as Rect,
          start: degrees(call.positionalArguments[1] as double),
          sweep: degrees(call.positionalArguments[2] as double),
          paint: call.positionalArguments[4] as Paint,
        )
      else if (call.memberName == #drawCircle)
        (
          rect: Rect.fromCircle(
            center: call.positionalArguments[0] as Offset,
            radius: call.positionalArguments[1] as double,
          ),
          start: 0.0,
          sweep: 360.0,
          paint: call.positionalArguments[2] as Paint,
        )
      else
        throw StateError('unexpected ${call.memberName}'),
  ];
}

/// Compose's determinate CircularProgressIndicator (ProgressIndicator.kt):
/// the track from `270 + sweep + min(sweep, gapSweep)` over
/// `360 - sweep - 2 min(sweep, gapSweep)`, then the indicator from 270 over
/// `sweep`, where the gap is `(gap + stroke) / (pi * width) * 360` degrees.
({double trackStart, double trackSweep, double sweep}) _compose(
  double progress, {
  double size = 158,
  double stroke = 26,
}) {
  final sweep = progress * 360;
  final gapSweep = (4 + stroke) / (math.pi * size) * 360;
  final gap = math.min(sweep, gapSweep);
  return (
    trackStart: 270 + sweep + gap,
    trackSweep: 360 - sweep - gap * 2,
    sweep: sweep,
  );
}

/// [degrees] as a direction, in 0..360.
double _norm(double degrees) => degrees % 360;

void _expectArc(
  _Arc arc, {
  required double start,
  required double sweep,
  required Color color,
  double size = 158,
  double stroke = 26,
}) {
  // Android draws a negative sweep back from its start: the same arc.
  if (sweep < 0) {
    start += sweep;
    sweep = -sweep;
  }
  expect(
    arc.rect,
    Rect.fromLTWH(stroke / 2, stroke / 2, size - stroke, size - stroke),
  );
  expect(arc.sweep, moreOrLessEquals(sweep, epsilon: 1e-9));
  if (sweep < 360) {
    expect(_norm(arc.start), moreOrLessEquals(_norm(start), epsilon: 1e-9));
  }
  expect(arc.paint.color, isSameColorAs(color));
  expect(arc.paint.style, PaintingStyle.stroke);
  expect(arc.paint.strokeWidth, stroke);
  expect(arc.paint.strokeCap, StrokeCap.round);
}

String? _valueOf(WidgetTester tester) => tester
    .getSemantics(
      find.descendant(
        of: find.byType(M3EAnimatedRingProgress),
        matching: find.byType(CustomPaint),
      ),
    )
    .value;

void main() {
  group('M3EAnimatedRingProgress, as the KMP M3EAnimatedRingProgress', () {
    testWidgets('a 158dp ring by default, with the child centred', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const M3EAnimatedRingProgress(
            value: 0.62,
            child: SizedBox(width: 40, height: 20),
          ),
        ),
      );
      final ring = tester.getRect(find.byType(M3EAnimatedRingProgress));
      expect(ring.size, const Size(158, 158));
      expect(tester.getCenter(find.byType(SizedBox).last), ring.center);

      await tester.pumpWidget(
        _app(const M3EAnimatedRingProgress(value: 0.62, size: 96)),
      );
      expect(
        tester.getSize(find.byType(M3EAnimatedRingProgress)),
        const Size(96, 96),
      );
    });

    testWidgets('draws Compose\'s track and indicator: primary on '
        'secondaryContainer, round, 26 thick', (tester) async {
      await tester.pumpWidget(_app(const M3EAnimatedRingProgress(value: 0.62)));
      final arcs = _paintedArcs(tester);
      final expected = _compose(0.62);
      expect(arcs, hasLength(2));
      _expectArc(
        arcs[0],
        start: expected.trackStart,
        sweep: expected.trackSweep,
        color: _cs.secondaryContainer,
      );
      _expectArc(arcs[1], start: 270, sweep: 223.2, color: _cs.primary);
    });

    testWidgets('a small value shrinks the gap with it, as Compose\'s '
        'min(sweep, gapSweep)', (tester) async {
      await tester.pumpWidget(_app(const M3EAnimatedRingProgress(value: 0.01)));
      final arcs = _paintedArcs(tester);
      // 3.6 degrees done: less than the gap, so each gap is 3.6 too.
      _expectArc(
        arcs[0],
        start: 270 + 3.6 * 2,
        sweep: 360 - 3.6 * 3,
        color: _cs.secondaryContainer,
      );
      _expectArc(arcs[1], start: 270, sweep: 3.6, color: _cs.primary);
    });

    testWidgets('at 0, only the whole track; at 1, the whole ring with the '
        'track under it', (tester) async {
      await tester.pumpWidget(_app(const M3EAnimatedRingProgress(value: 0)));
      var arcs = _paintedArcs(tester);
      // No sweep draws nothing, round caps included, as Android's drawArc.
      expect(arcs, hasLength(1));
      _expectArc(
        arcs[0],
        start: 270,
        sweep: 360,
        color: _cs.secondaryContainer,
      );

      await tester.pumpWidget(
        _app(const M3EAnimatedRingProgress(value: 1), disableAnimations: true),
      );
      arcs = _paintedArcs(tester);
      final expected = _compose(1);
      // The track's sweep is negative: it is drawn back over the start.
      expect(expected.trackSweep, lessThan(0));
      _expectArc(
        arcs[0],
        start: expected.trackStart,
        sweep: expected.trackSweep,
        color: _cs.secondaryContainer,
      );
      _expectArc(arcs[1], start: 270, sweep: 360, color: _cs.primary);
    });

    testWidgets('its size, stroke and colours', (tester) async {
      const active = Color(0xFF00AA00);
      const track = Color(0xFFEEEEEE);
      await tester.pumpWidget(
        _app(
          const M3EAnimatedRingProgress(
            value: 0.25,
            size: 100,
            strokeWidth: 10,
            activeColor: active,
            trackColor: track,
          ),
        ),
      );
      final arcs = _paintedArcs(tester);
      final expected = _compose(0.25, size: 100, stroke: 10);
      _expectArc(
        arcs[0],
        start: expected.trackStart,
        sweep: expected.trackSweep,
        color: track,
        size: 100,
        stroke: 10,
      );
      _expectArc(
        arcs[1],
        start: 270,
        sweep: 90,
        color: active,
        size: 100,
        stroke: 10,
      );
    });

    testWidgets('fills clockwise from 12 o\'clock in a right-to-left layout '
        'too', (tester) async {
      await tester.pumpWidget(
        _app(
          const M3EAnimatedRingProgress(value: 0.62),
          direction: TextDirection.rtl,
        ),
      );
      final arcs = _paintedArcs(tester);
      _expectArc(arcs[1], start: 270, sweep: 223.2, color: _cs.primary);
    });

    testWidgets('a change follows Compose\'s progress spring (no bounce, '
        'stiffness 50) and repaints only the ring', (tester) async {
      final neighbour = _Neighbour();
      Widget page(double value) => _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(painter: neighbour, size: const Size(100, 100)),
            M3EAnimatedRingProgress(value: value),
          ],
        ),
      );
      await tester.pumpWidget(page(0.2));
      await tester.pumpWidget(page(0.8));
      final before = neighbour.paints;
      final spring = SpringSimulation(
        SpringDescription.withDampingRatio(mass: 1, stiffness: 50, ratio: 1),
        0.2,
        0.8,
        0,
        tolerance: const Tolerance(distance: 0.001),
      );
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final arcs = _paintedArcs(tester);
      expect(
        arcs[1].sweep,
        moreOrLessEquals(spring.x(1.0) * 360, epsilon: 1e-6),
      );
      expect(arcs[1].sweep, lessThan(0.8 * 360));
      expect(neighbour.paints - before, 0);
      // Screen readers hear where it is going.
      expect(_valueOf(tester), '80%');

      await tester.pumpAndSettle();
      expect(
        _paintedArcs(tester)[1].sweep,
        moreOrLessEquals(288, epsilon: 1e-9),
      );
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('jumps under reduced motion ($name)', (tester) async {
        Widget ring(double value) => _app(
          M3EAnimatedRingProgress(value: value),
          disableAnimations: disable,
          reduceMotion: reduce,
        );
        await tester.pumpWidget(ring(0.2));
        await tester.pumpWidget(ring(0.8));
        expect(tester.binding.transientCallbackCount, 0);
        expect(
          _paintedArcs(tester)[1].sweep,
          moreOrLessEquals(288, epsilon: 1e-9),
        );
      });
    }

    testWidgets('clamps to 0..1, and shows a value that is not finite as 0', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const M3EAnimatedRingProgress(value: 1.5)));
      expect(_paintedArcs(tester)[1].sweep, 360);
      expect(_valueOf(tester), '100%');

      await tester.pumpWidget(
        _app(const M3EAnimatedRingProgress(value: double.nan)),
      );
      await tester.pumpAndSettle();
      expect(_paintedArcs(tester), hasLength(1));
      expect(_valueOf(tester), '0%');
      handle.dispose();
    });

    testWidgets('is a progress bar to assistive tech, and the child is read '
        'on its own', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(const M3EAnimatedRingProgress(value: 0.62, child: Text('62%'))),
      );
      final ring = tester.getSemantics(
        find.descendant(
          of: find.byType(M3EAnimatedRingProgress),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(ring.getSemanticsData().role, SemanticsRole.progressBar);
      expect(ring.value, '62%');
      expect(ring.getSemanticsData().minValue, '0');
      expect(ring.getSemanticsData().maxValue, '100');
      expect(ring.label, isEmpty);
      final text = tester.getSemantics(find.text('62%'));
      expect(text.label, '62%');
      expect(identical(text, ring), isFalse);
      handle.dispose();
    });
  });
}

/// Counts its paints: a stand-in for the page around the ring.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}
