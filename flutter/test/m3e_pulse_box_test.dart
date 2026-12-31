// M3EPulseBox against the KMP kit's (M3ELoadingPrimitives.kt): it pulses,
// holds still under reduced motion and in a hidden tab, and repaints only
// itself. Its pulse never settles: these tests pump fixed durations.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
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
  home: Scaffold(body: child),
);

/// A 300-wide column that stretches its children, as KMP's fillMaxWidth().
Widget _stretched(Widget child) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: 300,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [child],
    ),
  ),
);

/// The opacity the box is drawn at.
double _opacity(WidgetTester tester) {
  final fade = find.descendant(
    of: find.byType(M3EPulseBox),
    matching: find.byType(FadeTransition),
  );
  if (fade.evaluate().isNotEmpty) {
    return tester.widget<FadeTransition>(fade).opacity.value;
  }
  return tester
      .widget<Opacity>(
        find.descendant(
          of: find.byType(M3EPulseBox),
          matching: find.byType(Opacity),
        ),
      )
      .opacity;
}

void main() {
  group('M3EPulseBox, as the KMP M3EPulseBox', () {
    testWidgets('is its height tall and as wide as its parent makes it', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_stretched(const M3EPulseBox(height: 72))));
      expect(tester.getSize(find.byType(M3EPulseBox)), const Size(300, 72));

      // KMP: "give it a width"; with none, there is nothing to see.
      await tester.pumpWidget(
        _app(const Center(child: M3EPulseBox(height: 72))),
      );
      expect(tester.getSize(find.byType(M3EPulseBox)), const Size(0, 72));

      await tester.pumpWidget(
        _app(
          const Center(
            child: SizedBox(width: 120, child: M3EPulseBox(height: 40)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(M3EPulseBox)), const Size(120, 40));
    });

    for (final (name, disable, reduce) in [
      ('Remove animations', true, false),
      ('iOS Reduce Motion', false, true),
    ]) {
      testWidgets('holds still at 0.85 under reduced motion ($name)', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            _stretched(const M3EPulseBox(height: 72)),
            disableAnimations: disable,
            reduceMotion: reduce,
          ),
        );
        expect(_opacity(tester), 0.85);
        // It asks for no frames.
        expect(tester.binding.transientCallbackCount, 0);
        await tester.pump(const Duration(milliseconds: 700));
        expect(_opacity(tester), 0.85);
      });
    }

    testWidgets('holds still where tickers are off, as in a hidden tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          TickerMode(
            enabled: false,
            child: _stretched(const M3EPulseBox(height: 72)),
          ),
        ),
      );
      expect(_opacity(tester), 0.85);
      expect(tester.binding.transientCallbackCount, 0);

      // Shown again, it starts over from 0.55.
      await tester.pumpWidget(
        _app(
          TickerMode(
            enabled: true,
            child: _stretched(const M3EPulseBox(height: 72)),
          ),
        ),
      );
      expect(_opacity(tester), 0.55);
      await tester.pump(const Duration(milliseconds: 600));
      expect(_opacity(tester), greaterThan(0.55));
    });

    testWidgets('its pulse repaints only itself', (tester) async {
      final neighbour = _Neighbour();
      await tester.pumpWidget(
        _app(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(painter: neighbour, size: const Size(100, 100)),
              const M3EPulseBox(height: 72),
            ],
          ),
        ),
      );
      await tester.pump();
      final before = neighbour.paints;
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(neighbour.paints - before, 0);
      expect(_opacity(tester), greaterThan(0.55));
    });
  });
}

/// Counts its paints: a stand-in for the page around the box.
class _Neighbour extends CustomPainter {
  int paints = 0;

  @override
  void paint(Canvas canvas, Size size) => paints++;

  @override
  bool shouldRepaint(_Neighbour oldDelegate) => false;
}
