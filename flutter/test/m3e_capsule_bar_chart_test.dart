// M3ECapsuleBarChart against the KMP kit's (M3EMotionAndBento.kt): where
// each bar's tap area is, the selection haptic, which labels show, what
// assistive tech is told, and the bars' contrast.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/primitives/m3e_capsule_bar_chart.dart'
    show capsuleLabelShown, capsuleLabelStep, capsuleMaxValue;
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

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

    test('otherwise every n-th: the fewest slots the widest fits across', () {
      // 31 days on a 360dp phone: 10.7dp slots, "31" 12dp wide.
      expect(capsuleLabelStep(10.7, 12, 4, 31), 2);
      expect(capsuleLabelStep(15, 26, 4, 12), 2);
      expect(capsuleLabelStep(10, 26, 4, 12), 3);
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
  });
}
