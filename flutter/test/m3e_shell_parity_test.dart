// The kit's own shell pieces against the KMP kit (com.m3e.uikit):
// M3EPageSkeleton (primitives/M3ELoadingPrimitives.kt) and M3ESpringTabStack
// (shell/M3ESpringSlideTabStack.kt).
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

// One theme for every pump: a new but unequal ThemeData would animate.
final _theme = M3ETheme.light();

Widget _stack(int index, List<Widget> tabs, {bool reduced = false}) =>
    MaterialApp(
      theme: _theme,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: Scaffold(
            body: M3ESpringTabStack(currentIndex: index, children: tabs),
          ),
        ),
      ),
    );

/// Records which tabs were built, and keeps a count that only its own
/// State knows.
class _Tab extends StatefulWidget {
  const _Tab(this.label);

  final String label;

  static final built = <String>[];

  @override
  State<_Tab> createState() => _TabState();
}

class _TabState extends State<_Tab> {
  int taps = 0;

  @override
  void initState() {
    super.initState();
    _Tab.built.add(widget.label);
  }

  @override
  Widget build(BuildContext context) {
    final tick = M3ETabActivationScope.maybeTickOf(context);
    return GestureDetector(
      onTap: () => setState(() => taps++),
      child: Center(child: Text('${widget.label} taps $taps tick $tick')),
    );
  }
}

const _tabs = [_Tab('A'), _Tab('B'), _Tab('C')];

void main() {
  group('M3EPageSkeleton, as KMP', () {
    testWidgets('lays out a 148 hero, two 92 tiles and two 68 items', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: const Scaffold(body: M3EPageSkeleton()),
        ),
      );
      final boxes = find.descendant(
        of: find.byType(M3EPageSkeleton),
        matching: find.byType(DecoratedBox),
      );
      // Column(padding horizontal 16, vertical 12; spacedBy 14) in 800x600:
      // the row's two boxes are 12 apart.
      expect(
        [
          for (final e in boxes.evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ],
        const [
          Rect.fromLTWH(16, 12, 768, 148),
          Rect.fromLTWH(16, 174, 378, 92),
          Rect.fromLTWH(406, 174, 378, 92),
          Rect.fromLTWH(16, 280, 768, 68),
          Rect.fromLTWH(16, 362, 768, 68),
        ],
      );
      final scheme = _theme.colorScheme;
      final decorations = [
        for (final e in boxes.evaluate())
          (e.widget as DecoratedBox).decoration as BoxDecoration,
      ];
      // M3EPulseBox: surfaceContainerHigh; cardShape (24) for the hero and
      // the tiles, tileShape (18) for the items.
      expect(decorations.map((d) => d.color).toSet(), {
        scheme.surfaceContainerHigh,
      });
      expect(decorations.map((d) => d.borderRadius).toList(), [
        BorderRadius.circular(24),
        BorderRadius.circular(24),
        BorderRadius.circular(24),
        BorderRadius.circular(18),
        BorderRadius.circular(18),
      ]);
    });

    testWidgets('holds still at 0.85 in a tab that is not showing, and '
        'pulses again from 0.55 when it shows', (tester) async {
      const tabs = [M3EPageSkeleton(), SizedBox()];
      final pulse = find.descendant(
        of: find.byType(M3EPageSkeleton, skipOffstage: false),
        matching: find.byType(FadeTransition, skipOffstage: false),
      );
      final still = find.descendant(
        of: find.byType(M3EPageSkeleton, skipOffstage: false),
        matching: find.byType(Opacity, skipOffstage: false),
      );
      await tester.pumpWidget(_stack(0, tabs));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        tester.widget<FadeTransition>(pulse.first).opacity.value,
        greaterThan(0.6),
      );

      // KMP: LocalM3ETabActive false, rememberPulseAlpha returns 0.85.
      await tester.pumpWidget(_stack(1, tabs));
      expect(pulse, findsNothing);
      expect(tester.widget<Opacity>(still.first).opacity, 0.85);
      await tester.pumpAndSettle();

      // A new infinite transition starts at 0.55.
      await tester.pumpWidget(_stack(0, tabs));
      expect(
        tester.widget<FadeTransition>(pulse.first).opacity.value,
        closeTo(0.55, 1e-9),
      );
    });
  });

  group('M3ESpringTabStack, as KMP', () {
    setUp(_Tab.built.clear);

    testWidgets('builds a tab when it is first switched to, then keeps it '
        'with its state', (tester) async {
      await tester.pumpWidget(_stack(0, _tabs));
      expect(_Tab.built, ['A']);

      await tester.tap(find.text('A taps 0 tick 0'));
      await tester.pump();
      await tester.pumpWidget(_stack(1, _tabs));
      await tester.pumpAndSettle();
      expect(_Tab.built, ['A', 'B']);

      await tester.pumpWidget(_stack(0, _tabs));
      await tester.pumpAndSettle();
      // Nothing built again, A kept its count, B stays in the tree, C was
      // never built.
      expect(_Tab.built, ['A', 'B']);
      expect(find.text('A taps 1 tick 1'), findsOneWidget);
      expect(find.text('B taps 0 tick 1', skipOffstage: false), findsOneWidget);
      expect(find.textContaining('C ', skipOffstage: false), findsNothing);
    });

    testWidgets('turns tickers off in the tabs that are not current', (
      tester,
    ) async {
      await tester.pumpWidget(_stack(0, _tabs));
      await tester.pumpWidget(_stack(1, _tabs));
      await tester.pumpAndSettle();
      bool ticking(String label) => TickerMode.valuesOf(
        tester.element(find.textContaining('$label ', skipOffstage: false)),
      ).enabled;
      expect(ticking('A'), isFalse);
      expect(ticking('B'), isTrue);
    });

    testWidgets('an index out of range that clamps to the same tab is no '
        'switch', (tester) async {
      await tester.pumpWidget(_stack(7, _tabs));
      await tester.pumpWidget(_stack(8, _tabs));
      // KMP compares the clamped indices: no tick, no slide.
      expect(find.text('C taps 0 tick 0'), findsOneWidget);
      // The app applies its first focus change a frame later.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a new tab count starts the ticks over and keeps the tabs '
        'built so far', (tester) async {
      await tester.pumpWidget(_stack(0, _tabs));
      await tester.pumpWidget(_stack(1, _tabs));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_stack(0, [..._tabs, const _Tab('D')]));
      await tester.pumpAndSettle();
      expect(_Tab.built, ['A', 'B']);
      expect(find.text('A taps 0 tick 0'), findsOneWidget);
      expect(find.text('B taps 0 tick 0', skipOffstage: false), findsOneWidget);
    });
  });
}
