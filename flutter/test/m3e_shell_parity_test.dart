// The kit's own shell pieces against the KMP kit (com.m3e.uikit):
// M3EPageSkeleton (primitives/M3ELoadingPrimitives.kt), M3ESpringSlideTabStack
// (shell/M3ESpringSlideTabStack.kt) and M3EScallopedBadge
// (primitives/M3EShapes.kt).
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/springs.dart';

// One theme for every pump: a new but unequal ThemeData would animate.
final _theme = M3ETheme.light();

Widget _stack(int index, List<Widget> tabs, {bool reduced = false}) =>
    MaterialApp(
      theme: _theme,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: Scaffold(
            body: M3ESpringSlideTabStack(currentIndex: index, children: tabs),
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

    testWidgets('shrinks its last parts in a short space, as KMP\'s Column '
        'gives each what height is left', (tester) async {
      Future<List<Rect>> boxesIn(
        double height, {
        bool scrollable = true,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: _theme,
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 400,
                  height: height,
                  child: M3EPageSkeleton(scrollable: scrollable),
                ),
              ),
            ),
          ),
        );
        return [
          for (final e
              in find
                  .descendant(
                    of: find.byType(M3EPageSkeleton),
                    matching: find.byType(DecoratedBox),
                  )
                  .evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ];
      }

      // 420 high, as the samples' box: 396 inside the padding, 350 for the
      // hero, the tiles, the first item and the gaps, 46 for the last item.
      expect(await boxesIn(420), const [
        Rect.fromLTWH(16, 12, 368, 148),
        Rect.fromLTWH(16, 174, 178, 92),
        Rect.fromLTWH(206, 174, 178, 92),
        Rect.fromLTWH(16, 280, 368, 68),
        Rect.fromLTWH(16, 362, 368, 46),
      ]);
      expect(tester.takeException(), isNull);

      // 200 high: the tiles get the 28 left after the hero and its gap, and
      // there is no room for the items or the gaps before them.
      expect(await boxesIn(200), const [
        Rect.fromLTWH(16, 12, 368, 148),
        Rect.fromLTWH(16, 174, 178, 14),
        Rect.fromLTWH(206, 174, 178, 14),
        Rect.fromLTWH(16, 188, 368, 0),
        Rect.fromLTWH(16, 188, 368, 0),
      ]);
      expect(tester.takeException(), isNull);

      // So in a bounded space without filling it.
      expect((await boxesIn(420, scrollable: false)).last.height, 46);
      expect(tester.takeException(), isNull);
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

  group('M3ESpringSlideTabStack, as KMP', () {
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

  group('M3EScallopedBadge, as KMP', () {
    const badge = M3EScallopedBadge(child: Icon(Icons.star));

    ({double scale, double degrees}) pose(WidgetTester tester) {
      final m = tester
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(M3EScallopedBadge, skipOffstage: false),
                  matching: find.byType(Transform, skipOffstage: false),
                )
                .first,
          )
          .transform;
      return (
        scale: math.sqrt(m[0] * m[0] + m[1] * m[1]),
        degrees: math.atan2(m[1], m[0]) * 180 / math.pi,
      );
    }

    void expectPose(WidgetTester tester, double scale, double degrees) {
      final p = pose(tester);
      expect(p.scale, closeTo(scale, 1e-6), reason: 'scale');
      expect(p.degrees, closeTo(degrees, 1e-6), reason: 'degrees');
    }

    testWidgets('is a 44dp cookie12Sided in primaryContainer, its icon 0.46 '
        'of that in onPrimaryContainer', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: const Scaffold(body: Center(child: badge)),
        ),
      );
      final scheme = _theme.colorScheme;
      expect(
        tester.getSize(find.byType(M3EScallopedBadge)),
        const Size(44, 44),
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(M3EScallopedBadge),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as ShapeDecoration;
      expect(decoration.color, scheme.primaryContainer);
      expect(
        decoration.shape,
        MaterialShapeBorder(shape: MaterialShapes.cookie12Sided),
      );
      expect(tester.getSize(find.byType(Icon)), const Size.square(44 * 0.46));
      expect(
        IconTheme.of(tester.element(find.byType(Icon))).color,
        scheme.onPrimaryContainer,
      );
      expect(
        tester.getCenter(find.byType(Icon)),
        tester.getCenter(find.byType(M3EScallopedBadge)),
      );
    });

    testWidgets('does not pop in the first tab', (tester) async {
      await tester.pumpWidget(_stack(0, const [badge, SizedBox()]));
      expectPose(tester, 1, 0);
      // The app applies its first focus change a frame later.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('does not pop outside a tab stack', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: _theme,
          home: const Scaffold(body: Center(child: badge)),
        ),
      );
      expectPose(tester, 1, 0);
      // The app applies its first focus change a frame later.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('pops when its tab is switched to: up from 0.86 on the '
        'theme\'s fast spatial spring, then upright from -10° on its default '
        'spatial spring', (tester) async {
      const tabs = [SizedBox(), badge];
      await tester.pumpWidget(_stack(0, tabs));
      // The first visit pops too: KMP raises the tick after composing.
      await tester.pumpWidget(_stack(1, tabs));
      expectPose(tester, 0.86, -10);

      // The scale first, the tilt held: KMP's animateTo calls run one
      // after the other.
      await tester.pump(const Duration(milliseconds: 40));
      expectPose(
        tester,
        springValue(
          expressive.fastSpatial,
          const Duration(milliseconds: 40),
          from: 0.86,
          to: 1,
        ),
        -10,
      );
      var waited = 0;
      // The scale is read back from the matrix, so it is 1 to within a
      // rounding once the spring has snapped there.
      while ((pose(tester).scale - 1).abs() > 1e-9 && waited < 1000) {
        expect(pose(tester).degrees, closeTo(-10, 1e-6));
        await tester.pump(const Duration(milliseconds: 1));
        waited++;
      }
      expectPose(tester, 1, -10);

      // Then, from the next frame, it turns upright.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final p = pose(tester);
      expect(p.scale, closeTo(1, 1e-6));
      expect(
        p.degrees,
        closeTo(
          springValue(
            expressive.defaultSpatial,
            const Duration(milliseconds: 100),
            from: -10,
            to: 0,
          ),
          1e-6,
        ),
      );
      await tester.pumpAndSettle();
      expectPose(tester, 1, 0);
    });

    testWidgets('pops again each time its tab comes back', (tester) async {
      const tabs = [SizedBox(), badge];
      await tester.pumpWidget(_stack(0, tabs));
      await tester.pumpWidget(_stack(1, tabs));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_stack(0, tabs));
      await tester.pumpAndSettle();
      expectPose(tester, 1, 0);

      await tester.pumpWidget(_stack(1, tabs));
      expectPose(tester, 0.86, -10);
      await tester.pumpAndSettle();
      expectPose(tester, 1, 0);
    });

    testWidgets('holds still with reduced motion on', (tester) async {
      const tabs = [SizedBox(), badge];
      await tester.pumpWidget(_stack(0, tabs, reduced: true));
      await tester.pumpWidget(_stack(1, tabs, reduced: true));
      expectPose(tester, 1, 0);
      // The app applies its first focus change a frame later.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('M3EExpressiveBadge pops the same way', (tester) async {
      final tabs = [
        const SizedBox(),
        M3EExpressiveBadge(
          size: 64,
          color: Colors.teal,
          shape: M3EExpressiveShapes.clover,
          child: const Icon(Icons.star),
        ),
      ];
      await tester.pumpWidget(_stack(0, tabs));
      await tester.pumpWidget(_stack(1, tabs));
      final m = tester
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(M3EExpressiveBadge),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform;
      expect(math.sqrt(m[0] * m[0] + m[1] * m[1]), closeTo(0.86, 1e-6));
      expect(math.atan2(m[1], m[0]) * 180 / math.pi, closeTo(-10, 1e-6));
      await tester.pumpAndSettle();
    });
  });
}
