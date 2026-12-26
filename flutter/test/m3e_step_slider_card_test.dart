// M3EStepSliderCard, as the KMP kit's M3EStepSliderCard (M3EFormControls.kt)
// and its tests (M3EComponentsBehaviourUiTest.kt): one selection haptic per
// stop reached, none on a continuous slider, a readout that shows the stop
// the thumb is at and counts through the stops between (at once under
// reduced motion), and the card's geometry and colours.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool disableAnimations = false,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      reduceMotion: reduceMotion,
    ),
    child: Directionality(textDirection: direction, child: child!),
  ),
  home: Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [child]),
    ),
  ),
);

/// The card, its value kept by a [StatefulBuilder]; [setValue] lets the test
/// play the caller.
class _Host {
  double value;
  late StateSetter _setState;
  _Host(this.value);

  void setValue(double next) => _setState(() => value = next);

  Widget build({
    int? divisions,
    double min = 0,
    double max = 100,
    String Function(double)? formatter,
    String? subtitle,
    TextDirection direction = TextDirection.ltr,
    bool disableAnimations = false,
    bool reduceMotion = false,
  }) => _app(
    StatefulBuilder(
      builder: (context, setState) {
        _setState = setState;
        return M3EStepSliderCard(
          title: 'Days',
          subtitle: subtitle,
          value: value,
          onChanged: (next) => setState(() => value = next),
          min: min,
          max: max,
          divisions: divisions,
          valueFormatter: formatter ?? (v) => v.toString(),
        );
      },
    ),
    direction: direction,
    disableAnimations: disableAnimations,
    reduceMotion: reduceMotion,
  );
}

/// Taps the slider's track at [fraction] of its width, from the start side.
Future<void> _tapAt(WidgetTester tester, double fraction) async {
  final track = tester.getRect(find.byType(Slider));
  final ltr =
      Directionality.of(tester.element(find.byType(Slider))) ==
      TextDirection.ltr;
  // Inside the track's ends, where a tap still lands on the slider.
  final dx = (track.width * (ltr ? fraction : 1 - fraction)).clamp(
    1.0,
    track.width - 1,
  );
  await tester.tapAt(Offset(track.left + dx, track.center.dy));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pluginChannel = MethodChannel('m3e_ui_kit/haptics');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> haptics;

  setUp(() {
    haptics = [];
    var now = Duration.zero;
    // Each haptic a second after the last, so the throttle drops none.
    M3EHaptics.clock = () => now += const Duration(seconds: 1);
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, (call) async {
      haptics.add('${call.method} ${call.arguments}');
      return true;
    });
  });

  tearDown(() {
    M3EHaptics.resetClock();
    M3EHaptics.resetThrottle();
    messenger.setMockMethodCallHandler(pluginChannel, null);
  });

  group('haptics, as the KMP card\'s', () {
    testWidgets('a continuous slider plays none, not even mid-range', (
      tester,
    ) async {
      // As Material's Slider: a continuous one has no stops to tick at.
      final host = _Host(50);
      await tester.pumpWidget(host.build());
      for (final fraction in [0.1, 0.49, 0.51, 0.9]) {
        await _tapAt(tester, fraction);
      }
      await tester.pumpAndSettle();
      expect(host.value, closeTo(90, 1));
      expect(haptics, isEmpty);
    });

    testWidgets('a stepped slider plays one selection haptic for each stop '
        'reached', (tester) async {
      // Stops at 0, 25, 50, 75 and 100 (KMP: steps = 3). The caller's 40 is
      // on none: the slider shows it at the nearest, 50.
      final host = _Host(40);
      await tester.pumpWidget(host.build(divisions: 4));
      expect(tester.widget<Slider>(find.byType(Slider)).value, 50);

      await _tapAt(tester, 0.5);
      expect(host.value, 40, reason: 'the thumb was already at 50');
      expect(haptics, isEmpty);

      await _tapAt(tester, 0.25);
      expect(host.value, 25);
      expect(haptics, hasLength(1), reason: '50 to 25');

      await _tapAt(tester, 1);
      expect(host.value, 100);
      expect(haptics, hasLength(2), reason: '25 to 100');

      // The caller resets the value; reaching 100 again is a stop reached.
      host.setValue(0);
      await tester.pump();
      await _tapAt(tester, 1);
      expect(host.value, 100);
      expect(haptics, hasLength(3), reason: '0 to 100');
      expect(haptics, everyElement('perform selection'));
    });

    testWidgets('a drag across the stops ticks once at each', (tester) async {
      final host = _Host(0);
      await tester.pumpWidget(host.build(divisions: 4));
      final track = tester.getRect(find.byType(Slider));
      final gesture = await tester.startGesture(
        Offset(track.left + 1, track.center.dy),
      );
      for (var i = 1; i <= 40; i++) {
        await gesture.moveTo(
          Offset(track.left + track.width * i / 40, track.center.dy),
        );
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(host.value, 100);
      // 25, 50, 75 and 100.
      expect(haptics, hasLength(4));
    });

    testWidgets('a caller that keeps its value gets one haptic for the stop '
        'it was offered', (tester) async {
      final asked = <double>[];
      await tester.pumpWidget(
        _app(
          M3EStepSliderCard(
            title: 'Days',
            value: 0,
            onChanged: asked.add,
            max: 100,
            divisions: 4,
            valueFormatter: (v) => '$v',
          ),
        ),
      );
      await _tapAt(tester, 0.5);
      await _tapAt(tester, 0.5);
      expect(asked, [50, 50]);
      expect(haptics, hasLength(1));
    });

    testWidgets('the stop the thumb is at is that stop, a rounding away: no '
        'haptic, and the caller hears nothing', (tester) async {
      // Stops at 0, 0.7/3, 1.4/3 and 0.7. Flutter's slider names the last
      // 0.6999999999999998 (0 + 3 × 0.7 / 3): the stop the thumb is at.
      final host = _Host(0.7);
      await tester.pumpWidget(host.build(max: 0.7, divisions: 3));
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0.7);
      await _tapAt(tester, 1);
      expect(host.value, 0.7);
      expect(haptics, isEmpty);
    });

    testWidgets('a stop reached is that stop\'s value: the upper bound is the '
        'upper bound', (tester) async {
      // 0 + 3 × 0.1 / 3 is 0.10000000000000002, past the slider's end.
      final host = _Host(0);
      await tester.pumpWidget(host.build(max: 0.1, divisions: 3));
      await _tapAt(tester, 1);
      expect(host.value, 0.1);
      expect(haptics, hasLength(1));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0.1);
      expect(tester.takeException(), isNull);
    });
  });

  // The formatter's calls are the readout's and the slider's: the slider
  // formats its value and the stops either side for assistive tech.
  group('the readout, as the KMP card\'s', () {
    testWidgets('shows the stop the thumb is at', (tester) async {
      final shown = <double>[];
      await tester.pumpWidget(
        _Host(40).build(
          divisions: 4,
          formatter: (v) {
            shown.add(v);
            return '$v';
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(shown.toSet(), {25, 50, 75});
      expect(_readout(tester), '50.0');
    });

    testWidgets('halfway between two stops shows the lower, where the thumb '
        'is, as the KMP card (Compose\'s SliderState)', (tester) async {
      final shown = <double>[];
      await tester.pumpWidget(
        _Host(12.5).build(
          divisions: 4,
          formatter: (v) {
            shown.add(v);
            return '$v';
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
      expect(shown.toSet(), {0, 25});
      expect(_readout(tester), '0.0');
    });

    testWidgets('stays in range on a continuous slider, where the thumb is', (
      tester,
    ) async {
      final shown = <double>[];
      final host = _Host(150);
      String formatter(double v) {
        shown.add(v);
        return '${v.round()}%';
      }

      await tester.pumpWidget(host.build(formatter: formatter));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 100);
      // A continuous slider's semantics step 5% of the range.
      expect(shown.toSet(), {95, 100});
      expect(_readout(tester), '100%');

      shown.clear();
      host.setValue(-50);
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
      expect(
        shown.every((v) => v >= 0 && v <= 100),
        isTrue,
        reason: 'in range: $shown',
      );
      expect(_readout(tester), '0%');
    });

    testWidgets('a value that is not a number shows the start', (tester) async {
      for (final divisions in [4, null]) {
        final shown = <double>[];
        await tester.pumpWidget(
          _Host(double.nan).build(
            divisions: divisions,
            formatter: (v) {
              shown.add(v);
              return '$v';
            },
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
        expect(_readout(tester), '0.0', reason: 'divisions $divisions');
      }
    });

    testWidgets('moves a value to the nearest stop, as StepSliderMath.snap', (
      tester,
    ) async {
      // The KMP test's cases: (value, min, max, divisions) to the stop.
      for (final (value, min, max, divisions, stop) in [
        (30.0, 0.0, 100.0, 4, 25.0),
        (40.0, 0.0, 100.0, 4, 50.0),
        (14.0, 10.0, 20.0, 2, 15.0),
        (30.0, 0.0, 100.0, null, 30.0),
        (5.0, 5.0, 5.0, 4, 5.0),
      ]) {
        await tester.pumpWidget(
          _Host(value).build(
            min: min,
            max: max,
            divisions: divisions,
            formatter: (v) => '$v',
          ),
        );
        // Settled: each case counts from the last one's value.
        await tester.pumpAndSettle();
        expect(
          _readout(tester),
          '$stop',
          reason: '$value in $min..$max / $divisions',
        );
      }
    });

    testWidgets('counts through the stops between', (tester) async {
      final shown = <double>[];
      final host = _Host(0);
      await tester.pumpWidget(
        host.build(
          divisions: 4,
          formatter: (v) {
            shown.add(v);
            return '$v';
          },
        ),
      );
      shown.clear();
      host.setValue(100);
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final stops = {0.0, 25.0, 50.0, 75.0, 100.0};
      expect(shown.every(stops.contains), isTrue, reason: 'only stops: $shown');
      expect(
        shown.any((v) => v == 50 || v == 75),
        isTrue,
        reason: 'the stops between: $shown',
      );
      expect(_readout(tester), '100.0');
    });

    testWidgets('on a continuous slider, counts through any value between', (
      tester,
    ) async {
      final shown = <double>[];
      final host = _Host(0);
      await tester.pumpWidget(
        host.build(
          formatter: (v) {
            shown.add(v);
            return '$v';
          },
        ),
      );
      shown.clear();
      host.setValue(100);
      await tester.pump();
      // On the theme's default effects spring, which never overshoots.
      const elapsed = Duration(milliseconds: 30);
      await tester.pump(elapsed);
      final progress = springProgress(expressive.defaultEffects, elapsed);
      expect(progress, inExclusiveRange(0.2, 0.9));
      expect(double.parse(_readout(tester)), closeTo(100 * progress, 0.5));
      await tester.pumpAndSettle();
      expect(_readout(tester), '100.0');
      expect(shown.every((v) => v >= 0 && v <= 100), isTrue, reason: '$shown');
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('jumps to the new value under reduced motion ($name)', (
        tester,
      ) async {
        final shown = <double>[];
        final host = _Host(0);
        Widget card() => host.build(
          divisions: 4,
          disableAnimations: disable,
          reduceMotion: reduce,
          formatter: (v) {
            shown.add(v);
            return '$v';
          },
        );
        await tester.pumpWidget(card());
        shown.clear();
        host.setValue(100);
        await tester.pump();
        // At once: no stop between, which only the slider's semantics name
        // (75, the stop before 100).
        expect(_readout(tester), '100.0');
        expect(shown.toSet(), {75, 100});
      });
    }
  });

  group('looks', () {
    testWidgets('a full-width tintedCardColor card with the card radius, '
        'padded 18 by 16; the slider 8dp below the header, 48dp high, its '
        'track from edge to edge', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _Host(25).build(
            divisions: 4,
            subtitle: 'Before a reminder',
            direction: direction,
          ),
        );
        final card = tester.getRect(find.byType(M3EStepSliderCard));
        expect(card.width, 800 - 32);
        final material = tester.widget<Material>(
          find
              .descendant(
                of: find.byType(M3EStepSliderCard),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(material.color, _cs.tintedCardColor);
        expect(
          material.shape,
          RoundedRectangleBorder(borderRadius: M3ERadius.cardBorder),
        );
        final title = tester.getRect(find.text('Days'));
        final subtitle = tester.getRect(find.text('Before a reminder'));
        final readout = tester.getRect(find.text('25.0'));
        final slider = tester.getRect(find.byType(Slider));
        expect(title.top - card.top, 16);
        expect(subtitle.top, title.bottom);
        expect(slider.top - subtitle.bottom, 8);
        expect(card.bottom - slider.bottom, 16);
        expect(slider.height, 48);
        expect(slider.left - card.left, 18);
        expect(card.right - slider.right, 18);
        expect(readout.center.dy, (title.top + subtitle.bottom) / 2);
        if (direction == TextDirection.ltr) {
          expect(title.left - card.left, 18);
          expect(card.right - readout.right, 18);
        } else {
          expect(card.right - title.right, 18);
          expect(readout.left - card.left, 18);
        }
        // The kit's theme gives every slider Compose's geometry.
        final s = SliderTheme.of(tester.element(find.byType(Slider)));
        expect(s.padding, const EdgeInsets.symmetric(vertical: 2));
      }
    });

    testWidgets('title cardTitle onSurface, subtitle supporting '
        'onSurfaceVariant, readout compactMetric primary', (tester) async {
      await tester.pumpWidget(
        _Host(25).build(divisions: 4, subtitle: 'Before a reminder'),
      );
      final typography = tester.element(find.text('Days')).m3eTypography;
      expect(
        tester.widget<Text>(find.text('Days')).style,
        typography.cardTitle.copyWith(color: _cs.onSurface),
      );
      expect(
        tester.widget<Text>(find.text('Before a reminder')).style,
        typography.supporting.copyWith(color: _cs.onSurfaceVariant),
      );
      expect(
        tester.widget<Text>(find.text('25.0')).style,
        typography.compactMetric.copyWith(color: _cs.primary),
      );
    });

    testWidgets('a blank subtitle shows nothing', (tester) async {
      await tester.pumpWidget(_Host(25).build(subtitle: ' '));
      expect(find.byType(Text), findsNWidgets(2));
    });

    testWidgets('Material\'s Slider, divisions as given, the caller\'s value '
        'kept in range', (tester) async {
      await tester.pumpWidget(_Host(140).build(divisions: 10));
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.divisions, 10);
      expect(slider.min, 0);
      expect(slider.max, 100);
      expect(slider.value, 100);
      expect(tester.takeException(), isNull);
    });

    testWidgets('right to left, the slider runs from the right', (
      tester,
    ) async {
      final host = _Host(0);
      await tester.pumpWidget(
        host.build(divisions: 4, direction: TextDirection.rtl),
      );
      await _tapAt(tester, 0.25);
      expect(host.value, 25);
      final track = tester.getRect(find.byType(Slider));
      await tester.tapAt(track.centerLeft + const Offset(1, 0));
      await tester.pump();
      expect(host.value, 100);
    });

    testWidgets('the slider is named by the title and says the readout, '
        'as the KMP card\'s; the title and readout are not said twice', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _Host(50).build(divisions: 4, subtitle: 'Each week'),
      );
      expect(
        tester.getSemantics(find.byType(Slider)),
        isSemantics(
          isSlider: true,
          label: 'Days',
          value: '50.0',
          increasedValue: '75.0',
          decreasedValue: '25.0',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      // Only the slider is named Days; the readout is no node.
      expect(find.bySemanticsLabel('Days'), findsOneWidget);
      expect(find.bySemanticsLabel('50.0'), findsNothing);
      expect(find.bySemanticsLabel('Each week'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}

/// The readout's text: the card's last text, after its title and subtitle.
String _readout(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(M3EStepSliderCard),
        matching: find.byType(Text),
      ),
    )
    .last
    .data!;
