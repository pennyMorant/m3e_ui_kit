// M3ECapsuleBarChart against the KMP kit's (kmp/m3e-uikit/.../primitives/
// M3EMotionAndBento.kt): the card, readout and bars, where each bar's tap
// area takes half the 8dp gap on each side
// (M3EAccessibilityUiTest.aTapBetweenTwoBarsPicksTheNearer), the bars as
// radio buttons and the readout as a live region
// (chartBarsAreChoicesAndTheReadoutIsALiveRegion), the selection haptic,
// the growth on the theme's default spatial spring and reduced motion, right-to-left, and the
// faint colours' contrast (M3EFaintColorContrastTest). The value the bars
// are relative to and which labels show are KMP's M3ECapsuleBarChartTest,
// case for case, and M3ECapsuleBarChartUiTest.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/primitives/m3e_capsule_bar_chart.dart'
    show capsuleBarWidth, capsuleLabelShown, capsuleLabelStep, capsuleMaxValue;
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

/// The seeds of the KMP kit's golden schemes (seed_scheme_goldens.dart).
const _goldenSeeds = [
  Color(0xFF0B6C7E),
  Color(0xFFFF0000),
  Color(0xFF4285F4),
  Color(0xFFFBBC05),
  Color(0xFF34A853),
  Color(0xFF9C27B0),
  Color(0xFF6750A4),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
];

final List<(String, ThemeData)> _goldenThemes = [
  for (final seed in _goldenSeeds)
    for (final brightness in Brightness.values)
      (
        '${seed.toARGB32().toRadixString(16)} ${brightness.name}',
        M3ETheme.build(
          seedColor: seed,
          useDynamicColor: false,
          brightness: brightness,
        ),
      ),
];

const _week = [
  M3EBarDatum(label: 'Mon', value: 10, formattedValue: r'$10.00'),
  M3EBarDatum(label: 'Tue', value: 20, formattedValue: r'$20.00'),
];

final List<M3EBarDatum> _days = [
  for (var day = 1; day <= 31; day++)
    M3EBarDatum(
      label: '$day',
      value: (day % 7 + 1).toDouble(),
      formattedValue: '$day',
    ),
];

final List<M3EBarDatum> _months = [
  for (final (index, month) in const [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ].indexed)
    M3EBarDatum(label: month, value: index + 1.0, formattedValue: month),
];

final List<M3EBarDatum> _longWeek = [
  for (final day in const [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', //
    'Sunday',
  ])
    M3EBarDatum(label: day, value: 1, formattedValue: day),
];

Widget _app(
  Widget child, {
  ThemeData? theme,
  bool disableAnimations = false,
  bool reduceMotion = false,
  TextDirection direction = TextDirection.ltr,
  double width = 300,
}) => MaterialApp(
  theme: theme ?? _theme,
  themeAnimationDuration: Duration.zero,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: width, child: child),
    ),
  ),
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

Finder get _bars => find.byWidgetPredicate(
  (widget) =>
      widget is CustomPaint &&
      widget.painter.runtimeType.toString() == '_CapsulePainter',
);

/// The bars' labels, each painted only when the chart shows it.
Finder get _shownLabels => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_ShownLabel',
);

/// The bar at [index], from the start of [_bars]: its canvas, and the
/// rounded rects it draws (the track, then the bar if any).
({Rect canvas, List<(RRect, Color)> drawn}) _bar(
  WidgetTester tester,
  int index,
) {
  final finder = _bars.at(index);
  final painter = tester.widget<CustomPaint>(finder).painter!;
  final canvas = _RecordingCanvas();
  final rect = tester.getRect(finder);
  painter.paint(canvas, rect.size);
  return (
    canvas: rect,
    drawn: [
      for (final call in canvas.calls)
        if (call.memberName == #drawRRect)
          (
            call.positionalArguments[0] as RRect,
            (call.positionalArguments[1] as Paint).color,
          )
        else
          throw StateError('unexpected ${call.memberName}'),
    ],
  );
}

Color _trackColor(ColorScheme cs) =>
    cs.surfaceContainerHighest.withValues(alpha: 0.55);

/// WCAG 2 contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// The contrast of [foreground], drawn with its alpha over [background].
double _drawnContrast(Color foreground, Color background) =>
    _contrast(Color.alphaBlend(foreground, background), background);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> events;

  setUp(() {
    events = [];
    var now = Duration.zero;
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      events.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  Widget chart({
    List<M3EBarDatum> data = _week,
    int selected = 1,
    double chartHeight = 132,
  }) => M3ECapsuleBarChart(
    data: data,
    selectedIndex: selected,
    onSelected: (index) => events.add('select $index'),
    chartHeight: chartHeight,
  );

  group('the chart\'s rules, as KMP\'s M3ECapsuleBarChartTest', () {
    List<M3EBarDatum> bars(List<double> values) => [
      for (final value in values)
        M3EBarDatum(label: '', value: value, formattedValue: ''),
    ];

    test('the largest value is the top, however small', () {
      expect(capsuleMaxValue(bars([0.002, 0.005])), 0.005);
      expect(capsuleMaxValue(bars([1e-6])), 1e-6);
      expect(capsuleMaxValue(bars([42, 120, 3])), 120);
    });

    test('a NaN value is left out', () {
      expect(capsuleMaxValue(bars([10, double.nan, 20])), 20);
      expect(capsuleMaxValue(bars([double.nan, 20])), 20);
    });

    test('an infinite value is left out', () {
      expect(capsuleMaxValue(bars([10, double.infinity, 20])), 20);
      expect(capsuleMaxValue(bars([double.negativeInfinity, 20])), 20);
    });

    test('negative values beside positive ones are left out', () {
      expect(capsuleMaxValue(bars([-50, 5])), 5);
    });

    test('with no value above 0 the top is 1', () {
      expect(capsuleMaxValue(bars([0, 0])), 1);
      expect(capsuleMaxValue(bars([-3, -1])), 1);
      expect(capsuleMaxValue(bars([double.nan, double.infinity])), 1);
      expect(capsuleMaxValue(const []), 1);
    });
    test('every label is drawn when the widest fits in a slot', () {
      expect(capsuleLabelStep(30, 26, 4, 12), 1);
      expect(capsuleLabelStep(30, 10, 4, 12), 1);
    });

    test('otherwise every n-th: the fewest slots the widest fits across', () {
      // 31 days on a 360dp phone: 10.7dp slots, "31" 12dp wide.
      expect(capsuleLabelStep(10.7, 12, 4, 31), 2);
      expect(capsuleLabelStep(15, 26, 4, 12), 2);
      expect(capsuleLabelStep(10, 26, 4, 12), 3);
    });

    test('at most every bar, which leaves the selected label alone', () {
      expect(capsuleLabelStep(1, 26, 4, 12), 12);
      expect(capsuleLabelStep(0, 12, 4, 12), 12);
      expect(capsuleLabelStep(1, 26, 4, 1), 1);
    });

    test('the selected label is drawn in place of the ones it would '
        'touch', () {
      List<int> shown(int count, int selected, int step) => [
        for (var index = 0; index < count; index++)
          if (capsuleLabelShown(index, selected, step)) index,
      ];
      expect(shown(12, 5, 1), List.generate(12, (index) => index));
      expect(shown(12, 7, 3), [0, 3, 7]);
      expect(shown(12, 6, 3), [0, 3, 6, 9]);
      expect(shown(12, 11, 2), [0, 2, 4, 6, 8, 11]);
      expect(shown(12, 5, 12), [5]);
    });

    test('drawn labels are always at least a step apart', () {
      for (var count = 1; count <= 40; count++) {
        for (var step = 1; step <= count; step++) {
          for (var selected = 0; selected < count; selected++) {
            final shown = [
              for (var index = 0; index < count; index++)
                if (capsuleLabelShown(index, selected, step)) index,
            ];
            expect(shown, contains(selected));
            for (var i = 1; i < shown.length; i++) {
              expect(
                shown[i] - shown[i - 1],
                greaterThanOrEqualTo(step),
                reason: '$count bars, every $step, selected $selected: $shown',
              );
            }
          }
        }
      }
    });
  });

  group('M3EBarDatum, as the KMP data class', () {
    test('compares by value', () {
      // Built at run time, so not canonicalised constants.
      final value = 10.0 + 0;
      final a = M3EBarDatum(label: 'Mon', value: value, formattedValue: r'$10');
      const b = M3EBarDatum(label: 'Mon', value: 10, formattedValue: r'$10');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(
        a,
        isNot(
          const M3EBarDatum(label: 'Tue', value: 10, formattedValue: r'$10'),
        ),
      );
      expect(
        a.toString(),
        r'M3EBarDatum(label: Mon, value: 10.0, formattedValue: $10)',
      );
    });
  });

  group('M3ECapsuleBarChart, as the KMP M3ECapsuleBarChart', () {
    testWidgets('draws nothing without data', (tester) async {
      await tester.pumpWidget(_app(chart(data: const [])));
      expect(tester.getSize(find.byType(M3ECapsuleBarChart)).height, 0);
      expect(
        find.descendant(
          of: find.byType(M3ECapsuleBarChart),
          matching: find.byWidgetPredicate((widget) => true),
        ),
        findsOneWidget, // an empty SizedBox
      );
    });

    testWidgets('a full-width tintedCardColor card with the 24dp corners', (
      tester,
    ) async {
      await tester.pumpWidget(_app(chart()));
      expect(tester.getSize(find.byType(M3ECapsuleBarChart)).width, 300);
      final card = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(M3ECapsuleBarChart),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(card.color, _cs.tintedCardColor);
      expect(
        card.shape,
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      );
      expect(card.clipBehavior, Clip.antiAlias);
    });

    testWidgets('the readout: the selected bar\'s label and value, 18dp in, '
        '14dp above the bars', (tester) async {
      await tester.pumpWidget(_app(chart()));
      final context = tester.element(find.byType(M3ECapsuleBarChart));
      final typography = context.m3eTypography;
      // 'Tue' is both the readout's label and the bar's.
      final label = tester.widget<Text>(find.text('Tue').first);
      expect(
        label.style,
        typography.supportingLabel.copyWith(color: _cs.onSurfaceVariant),
      );
      expect(tester.getTopLeft(find.text('Tue').first).dx, 18);
      final value = tester.widget<M3ECurrencyText>(
        find.byType(M3ECurrencyText),
      );
      expect(value.formatted, r'$20.00');
      expect(value.style, typography.compactMetric);
      expect(value.color, _cs.primary);
      expect(value.dimCents, isFalse);
      final valueRect = tester.getRect(find.byType(M3ECurrencyText));
      expect(valueRect.right, 300 - 18);

      final readoutBottom = math.max(
        tester.getRect(find.text('Tue').first).bottom,
        valueRect.bottom,
      );
      // The bars' column starts 14dp lower, and the canvas 4dp into it.
      expect(_bar(tester, 0).canvas.top, readoutBottom + 14 + 4);
      expect(tester.getTopLeft(find.byType(M3ECapsuleBarChart)).dy, 0);
      expect(tester.getRect(find.text('Tue').first).top, greaterThan(18 - 1));
    });

    testWidgets('lays the bars out 8dp apart, equally wide, each a capsule '
        '32 wide at most in a full-height track', (tester) async {
      await tester.pumpWidget(_app(chart()));
      // 300 less 18 on each side, less one gap, in two.
      const column = (300 - 36 - 8) / 2;
      final mon = _bar(tester, 0);
      final tue = _bar(tester, 1);
      expect(mon.canvas.left, 18);
      expect(mon.canvas.width, column);
      expect(mon.canvas.height, 132);
      expect(tue.canvas.left, 18 + column + 8);
      expect(tue.canvas.right, 300 - 18);

      const barWidth = 32.0;
      const left = (column - barWidth) / 2;
      const radius = Radius.circular(barWidth / 2);
      expect(mon.drawn, hasLength(2));
      expect(
        mon.drawn[0].$1,
        RRect.fromLTRBR(left, 0, left + barWidth, 132, radius),
      );
      expect(mon.drawn[0].$2, isSameColorAs(_trackColor(_cs)));
      // Mon: half of Tue's value.
      expect(
        mon.drawn[1].$1,
        RRect.fromLTRBR(left, 66, left + barWidth, 132, radius),
      );
      expect(
        mon.drawn[1].$2,
        isSameColorAs(_cs.primary.withValues(alpha: 0.72)),
      );
      // Tue: the largest, full height.
      expect(
        tue.drawn.last.$1,
        RRect.fromLTRBR(left, 0, left + barWidth, 132, radius),
      );
      expect(tue.drawn.last.$2, isSameColorAs(_cs.primary));

      // Labels: chipLabel, primary when selected, 6dp under the canvas.
      final context = tester.element(find.byType(M3ECapsuleBarChart));
      final chip = context.m3eTypography.chipLabel;
      expect(
        tester.widget<Text>(find.text('Mon')).style,
        chip.copyWith(color: _cs.onSurfaceVariant),
      );
      expect(
        tester.widget<Text>(find.text('Tue').last).style,
        chip.copyWith(color: _cs.primary),
      );
      expect(tester.getTopLeft(find.text('Mon')).dy, mon.canvas.bottom + 6);
      expect(tester.getCenter(find.text('Mon')).dx, mon.canvas.center.dx);
      // 4dp under the label, and the card's 18.
      expect(
        tester.getBottomLeft(find.byType(M3ECapsuleBarChart)).dy,
        tester.getBottomLeft(find.text('Mon')).dy + 4 + 18,
      );
      // Half height shows in a taller track.
      await tester.pumpWidget(_app(chart(chartHeight: 300)));
      expect(_bar(tester, 0).drawn.last.$1.top, 150);
    });

    testWidgets('a bar is never lower than 8% of the track, nor than it is '
        'wide', (tester) async {
      final data = [
        for (final (i, value) in <double>[1, 50, 0, -5, 100, 100, 100].indexed)
          M3EBarDatum(label: 'D$i', value: value, formattedValue: '$value'),
      ];
      await tester.pumpWidget(_app(chart(data: data, chartHeight: 400)));
      final bar = _bar(tester, 0);
      final barWidth = bar.canvas.width * 0.62;
      // 8% of 400 is 32, more than the bar is wide here.
      expect(barWidth, lessThan(32));
      for (final index in [0, 2, 3]) {
        expect(_bar(tester, index).drawn.last.$1.height, 32);
      }
      expect(_bar(tester, 1).drawn.last.$1.height, 200);

      // In a short track the width wins.
      await tester.pumpWidget(_app(chart(data: data, chartHeight: 60)));
      await tester.pumpAndSettle();
      expect(
        _bar(tester, 0).drawn.last.$1.height,
        moreOrLessEquals(_bar(tester, 0).canvas.width * 0.62),
      );
    });

    testWidgets('on a tablet the bars stay narrow, and tell their values '
        'apart', (tester) async {
      expect(capsuleBarWidth(8), 10);
      expect(capsuleBarWidth(40), closeTo(24.8, 1e-9));
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          M3ECapsuleBarChart(
            data: const [
              M3EBarDatum(label: 'Mon', value: 40, formattedValue: '40'),
              M3EBarDatum(label: 'Tue', value: 50, formattedValue: '50'),
              M3EBarDatum(label: 'Wed', value: 100, formattedValue: '100'),
            ],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
          width: 1000,
        ),
      );
      final bars = [for (var i = 0; i < 3; i++) _bar(tester, i).drawn[1].$1];
      expect([for (final bar in bars) bar.width], everyElement(32));
      expect(bars[0].height, closeTo(132 * 0.4, 0.01));
      expect(bars[1].height, closeTo(132 * 0.5, 0.01));
    });

    testWidgets('tapping a bar plays a selection haptic, then calls '
        'onSelected; the selected bar does nothing', (tester) async {
      await tester.pumpWidget(_app(chart()));
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'select 0']);

      events.clear();
      await tester.tap(find.text('Tue').last);
      await tester.pumpAndSettle();
      expect(events, isEmpty);
    });

    testWidgets('a bar\'s label is under a tap on it, so a test can tap the '
        'text without a warning', (tester) async {
      await tester.pumpWidget(_app(chart()));
      expect(find.text('Mon').hitTestable(), findsOneWidget);
      // The readout and the bar's own label.
      expect(find.text('Tue').hitTestable(), findsNWidgets(2));
    });

    testWidgets('a tap between two bars picks the nearer', (tester) async {
      await tester.pumpWidget(_app(chart()));
      // Halfway between the two bars' centres is the middle of the 8dp gap
      // between the bars; 2dp toward Mon is still in it, nearer Mon.
      final mon = tester.getCenter(find.text('Mon'));
      final tue = tester.getCenter(find.text('Tue').last);
      final middle = (mon.dx + tue.dx) / 2;
      expect(middle, 18 + (300 - 36 - 8) / 2 + 4);
      await tester.tapAt(Offset(middle - 2, mon.dy));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'select 0']);

      events.clear();
      await tester.pumpWidget(_app(chart(selected: 0)));
      await tester.tapAt(Offset(middle + 2, mon.dy));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'select 1']);
    });

    testWidgets('the first and last bars take half a gap beyond them, into '
        'the card\'s padding, and no more', (tester) async {
      await tester.pumpWidget(_app(chart()));
      final y = tester.getCenter(find.text('Mon')).dy;
      await tester.tapAt(Offset(18 - 3, y));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'select 0']);
      events.clear();
      await tester.tapAt(Offset(18 - 5, y));
      await tester.pumpAndSettle();
      expect(events, isEmpty);
    });

    testWidgets('the press ripple: onSurface at 10%, over the bar\'s column '
        'only, in 12dp corners', (tester) async {
      await tester.pumpWidget(_app(chart()));
      final ink = find.descendant(
        of: find.byType(M3ECapsuleBarChart),
        matching: find.byWidgetPredicate((widget) => widget is InkResponse),
      );
      expect(ink, findsNWidgets(2));
      final response = tester.widget<InkResponse>(ink.first);
      expect(response.splashFactory, InkRipple.splashFactory);
      expect(response.splashColor, _cs.onSurface.withValues(alpha: 0.10));
      expect(response.hoverColor, _cs.onSurface.withValues(alpha: 0.08));
      expect(response.focusColor, _cs.onSurface.withValues(alpha: 0.10));
      expect(response.highlightColor, Colors.transparent);
      expect(response.borderRadius, BorderRadius.circular(12));
      expect(response.containedInkWell, isTrue);

      // The whole slot takes taps; the ink stays 4dp in on each side.
      final slot = tester.getRect(ink.first);
      expect(slot.left, 18 - 4);
      expect(slot.width, (300 - 36 - 8) / 2 + 8);
      final box = tester.renderObject<RenderBox>(ink.first);
      expect(
        response.getRectCallback(box)!(),
        Rect.fromLTWH(4, 0, slot.width - 8, slot.height),
      );

      // Drawn over the bar, in a Material of its own above the column.
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Mon')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final inkLayer = tester.renderObject(
        find.ancestor(of: ink.first, matching: find.byType(Material)).first,
      );
      expect(
        inkLayer,
        paints
          ..clipRRect(
            rrect: RRect.fromLTRBR(
              4,
              0,
              slot.width - 4,
              slot.height,
              const Radius.circular(12),
            ),
          )
          ..circle(color: _cs.onSurface.withValues(alpha: 0.10)),
      );
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('clamps the selected index to the data', (tester) async {
      await tester.pumpWidget(_app(chart(selected: 7)));
      expect(find.text(r'$20.00'), findsOneWidget);
      expect(_bar(tester, 1).drawn.last.$2, isSameColorAs(_cs.primary));
      await tester.pumpWidget(_app(chart(selected: -3)));
      expect(find.text(r'$10.00'), findsOneWidget);
      expect(_bar(tester, 0).drawn.last.$2, isSameColorAs(_cs.primary));
    });

    testWidgets('a bar starts at its height; a change grows it on the '
        'theme\'s default spatial spring, never past the top, repainting '
        'only the bars', (tester) async {
      final neighbour = _Neighbour();
      Widget page(double mon) => _app(
        Column(
          children: [
            CustomPaint(painter: neighbour, size: const Size(100, 40)),
            chart(
              data: [
                M3EBarDatum(label: 'Mon', value: mon, formattedValue: r'$'),
                _week[1],
              ],
              // Tall enough that half height is more than the bar's width.
              chartHeight: 300,
            ),
          ],
        ),
      );
      await tester.pumpWidget(page(10));
      // No growth on the first frame.
      expect(_bar(tester, 0).drawn.last.$1.top, 150);

      await tester.pumpWidget(page(20));
      final before = neighbour.paints;
      var elapsed = 0;
      var overshot = false;
      for (var ms = 20; ms <= 400; ms += 20) {
        await tester.pump(Duration(milliseconds: ms - elapsed));
        elapsed = ms;
        final progress = springProgress(
          expressive.defaultSpatial,
          Duration(milliseconds: ms),
        );
        overshot |= progress > 1;
        // The spring overshoots; the bar stops at the chart's top.
        final ratio = math.min(0.5 + 0.5 * progress, 1.0);
        expect(
          _bar(tester, 0).drawn.last.$1.top,
          moreOrLessEquals(300 - 300 * ratio, epsilon: 1e-9),
          reason: 'at ${ms}ms',
        );
      }
      expect(overshot, isTrue, reason: 'the test sees the overshoot');
      expect(neighbour.paints - before, 0);
      await tester.pumpAndSettle();
      expect(_bar(tester, 0).drawn.last.$1.top, 0);
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('a change jumps under reduced motion ($name)', (
        tester,
      ) async {
        Widget page(double mon) => _app(
          chart(
            data: [
              M3EBarDatum(label: 'Mon', value: mon, formattedValue: r'$'),
              _week[1],
            ],
          ),
          disableAnimations: disable,
          reduceMotion: reduce,
        );
        await tester.pumpWidget(page(10));
        await tester.pumpWidget(page(20));
        expect(tester.binding.transientCallbackCount, 0);
        expect(_bar(tester, 0).drawn.last.$1.top, 0);
      });
    }

    testWidgets('a value that is not a number draws its track and no bar, '
        'as Compose\'s NaN, and leaves the other bars as they are', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          chart(
            data: const [
              M3EBarDatum(label: 'Mon', value: double.nan, formattedValue: '?'),
              M3EBarDatum(label: 'Tue', value: 20, formattedValue: r'$20'),
              M3EBarDatum(label: 'Wed', value: 10, formattedValue: r'$10'),
            ],
            chartHeight: 300,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_bar(tester, 0).drawn, hasLength(1));
      // The largest finite value, 20, is the top.
      expect(_bar(tester, 1).drawn, hasLength(2));
      expect(_bar(tester, 1).drawn.last.$1.top, 0);
      expect(_bar(tester, 2).drawn.last.$1.top, 150);
    });

    testWidgets('the largest bar reaches the top however small the values', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          chart(
            data: const [
              M3EBarDatum(label: 'a', value: 0.002, formattedValue: '0.002'),
              M3EBarDatum(label: 'b', value: 0.004, formattedValue: '0.004'),
            ],
            chartHeight: 300,
          ),
        ),
      );
      expect(_bar(tester, 1).drawn.last.$1.top, 0);
      expect(_bar(tester, 0).drawn.last.$1.top, 150);
    });

    testWidgets('labels stay on one line wherever they do not fit', (
      tester,
    ) async {
      // A month by day and a year by month on a 360dp phone, and a week
      // whose day names are long for its bars.
      for (final data in [_days, _months, _longWeek]) {
        await tester.pumpWidget(
          _app(chart(data: data, selected: 4), width: 360),
        );
        final context = tester.element(find.byType(M3ECapsuleBarChart));
        final style = context.m3eTypography.chipLabel;
        final lineHeight = style.fontSize! * style.height!;
        for (final bar in data) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(bar.label).last,
          );
          expect(
            paragraph.size.height,
            lineHeight,
            reason: '"${bar.label}" is ${paragraph.size.height} high',
          );
          // Whole: as wide as the line it makes.
          expect(
            paragraph.size.width,
            paragraph.getMaxIntrinsicWidth(double.infinity),
            reason: '"${bar.label}" is cut',
          );
        }
      }
    });

    testWidgets('labels that do not fit show every n-th and the selected '
        'one, painted whole and never touching; each still names its bar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (data, selected) in [
        (_days, 14),
        (_days, 0),
        (_days, 30),
        (_months, 4),
        (_week, 1),
      ]) {
        await tester.pumpWidget(
          _app(chart(data: data, selected: selected), width: 360),
        );
        // A bar's label: the last text of its name (the readout shows the
        // selected bar's first).
        Finder label(int index) => find.text(data[index].label).last;
        final labels = [
          for (var index = 0; index < data.length; index++)
            tester.getRect(label(index)),
        ];
        final slot = (360 - 36 + 8) / data.length;
        final widest = labels.map((rect) => rect.width).reduce(math.max);
        final step = capsuleLabelStep(slot, widest, 4, data.length);
        final shown = [
          for (var index = 0; index < data.length; index++)
            if (capsuleLabelShown(index, selected, step)) index,
        ];
        expect(shown, contains(selected));
        if (data == _days) expect(step, greaterThan(1));
        for (var index = 0; index < data.length; index++) {
          final painter = tester.renderObject(
            find.ancestor(of: label(index), matching: _shownLabels).first,
          );
          // Painted only when shown, and then the whole label.
          expect(
            painter,
            shown.contains(index)
                ? (paints..something(
                    (method, arguments) => method == #drawParagraph,
                  ))
                : paintsNothing,
            reason: '"${data[index].label}", selected $selected, every $step',
          );
          // Its own width, on one line, centred on its bar.
          expect(
            labels[index].center.dx,
            moreOrLessEquals(_bar(tester, index).canvas.center.dx),
          );
          expect(tester.getSemantics(label(index)).label, data[index].label);
        }
        for (var i = 1; i < shown.length; i++) {
          final gap = labels[shown[i]].left - labels[shown[i - 1]].right;
          expect(gap, greaterThanOrEqualTo(4), reason: '$shown');
        }
      }
      handle.dispose();
    });

    testWidgets('mirrors in a right-to-left layout', (tester) async {
      await tester.pumpWidget(_app(chart(), direction: TextDirection.rtl));
      // The first bar on the right, the readout's label too.
      expect(_bar(tester, 0).canvas.right, 300 - 18);
      expect(tester.getCenter(find.text('Mon')).dx, greaterThan(150));
      expect(tester.getTopRight(find.text('Tue').first).dx, 300 - 18);
      expect(tester.getTopLeft(find.byType(M3ECurrencyText)).dx, 18);
      // A tap between the bars still picks the nearer.
      final mon = tester.getCenter(find.text('Mon'));
      final tue = tester.getCenter(find.text('Tue').last);
      await tester.tapAt(Offset((mon.dx + tue.dx) / 2 + 2, mon.dy));
      await tester.pumpAndSettle();
      expect(events, ['perform selection', 'select 0']);
    });

    testWidgets('the bars are radio buttons in a radio group, named by '
        'their labels; the readout is a live region (Android)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(chart()));
      for (final (finder, label, checked) in [
        (find.text('Mon'), 'Mon', false),
        (find.text('Tue').last, 'Tue', true),
      ]) {
        final node = tester.getSemantics(finder);
        expect(
          node,
          isSemantics(
            label: label,
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: checked,
            hasSelectedState: false,
            isButton: false,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
        );
        expect(node.parent!.getSemanticsData().role, SemanticsRole.radioGroup);
      }

      final readout = tester.getSemantics(
        find.bySemanticsLabel(r'Tue, $20.00'),
      );
      expect(readout, isSemantics(label: r'Tue, $20.00', isLiveRegion: true));
      // Its texts are not read again.
      expect(find.bySemanticsLabel(r'$20.00'), findsNothing);

      // A new selection changes what the live region says.
      await tester.pumpWidget(_app(chart(selected: 0)));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(r'Mon, $10.00')),
        isSemantics(label: r'Mon, $10.00', isLiveRegion: true),
      );
      expect(
        tester.getSemantics(find.text('Mon').last),
        isSemantics(
          label: 'Mon',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('on iOS, also selected, with Radio\'s "not selected" hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(chart()));
      for (final (finder, label, checked) in [
        (find.text('Mon'), 'Mon', false),
        (find.text('Tue').last, 'Tue', true),
      ]) {
        expect(
          tester.getSemantics(finder),
          isSemantics(
            label: label,
            hint: checked ? '' : 'Not selected',
            isInMutuallyExclusiveGroup: true,
            hasCheckedState: true,
            isChecked: checked,
            hasSelectedState: true,
            isSelected: checked,
            hasTapAction: true,
            isFocusable: true,
          ),
        );
      }
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('the bars keep 3:1 against the track, and 0.72 is the lowest '
        'unselected alpha that does, across the golden seeds', (tester) async {
      var lowerFails = false;
      for (final (name, theme) in _goldenThemes) {
        await tester.pumpWidget(_app(chart(), theme: theme));
        final cs = theme.colorScheme;
        final mon = _bar(tester, 0).drawn;
        final tue = _bar(tester, 1).drawn;
        expect(mon[0].$2, isSameColorAs(_trackColor(cs)));
        final track = Color.alphaBlend(mon[0].$2, cs.tintedCardColor);
        for (final (selected, bar) in [(false, mon[1].$2), (true, tue[1].$2)]) {
          final ratio = _drawnContrast(bar, track);
          expect(
            ratio,
            greaterThanOrEqualTo(3),
            reason: '$name selected=$selected: $ratio',
          );
        }
        lowerFails |=
            _drawnContrast(cs.primary.withValues(alpha: 0.71), track) < 3;
      }
      expect(lowerFails, isTrue);
    });

    testWidgets('the readout\'s value keeps 4.5:1 on the card, which dimmed '
        'cents would not everywhere', (tester) async {
      var dimmedFails = false;
      for (final (name, theme) in _goldenThemes) {
        await tester.pumpWidget(_app(chart(), theme: theme));
        final cs = theme.colorScheme;
        final value = tester.widget<M3ECurrencyText>(
          find.byType(M3ECurrencyText),
        );
        expect(
          _contrast(value.color, cs.tintedCardColor),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
        // M3ECurrencyText dims cents to 69%.
        dimmedFails |=
            _drawnContrast(
              value.color.withValues(alpha: 0.69),
              cs.tintedCardColor,
            ) <
            4.5;
      }
      expect(dimmedFails, isTrue);
    });
  });
}

/// Counts its paints: a stand-in for the page around the chart.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}
