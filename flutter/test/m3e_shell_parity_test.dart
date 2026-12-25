// The kit's own shell pieces against the KMP kit (com.m3e.uikit):
// M3EPageSkeleton (primitives/M3ELoadingPrimitives.kt), M3ESpringSlideTabStack
// (shell/M3ESpringSlideTabStack.kt) and M3EScallopedBadge
// (primitives/M3EShapes.kt).
import 'dart:math' as math;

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

/// Compose's (and Flutter's) under-damped spring from rest, written out:
/// x(t) = to + (from - to)·e^(−ζω t)·(cos ω_d t + ζω/ω_d · sin ω_d t).
double _spring(double from, double to, double ratio, double stiffness, int ms) {
  final t = ms / 1000;
  final omega = math.sqrt(stiffness);
  final decay = ratio * omega;
  final damped = omega * math.sqrt(1 - ratio * ratio);
  return to +
      (from - to) *
          math.exp(-decay * t) *
          (math.cos(damped * t) + decay / damped * math.sin(damped * t));
}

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

    testWidgets('pops when its tab is switched to: up from 0.86 on '
        'spring(0.52, 360), then upright from -10° on spring(0.65, 320)', (
      tester,
    ) async {
      const tabs = [SizedBox(), badge];
      await tester.pumpWidget(_stack(0, tabs));
      // The first visit pops too: KMP raises the tick after composing.
      await tester.pumpWidget(_stack(1, tabs));
      expectPose(tester, 0.86, -10);

      // The scale first, the tilt held: KMP's animateTo calls run one
      // after the other.
      await tester.pump(const Duration(milliseconds: 100));
      expectPose(tester, _spring(0.86, 1, 0.52, 360, 100), -10);
      await tester.pump(const Duration(milliseconds: 182));
      expectPose(tester, _spring(0.86, 1, 0.52, 360, 282), -10);

      // Compose ends the scale spring at 283 ms, then turns.
      await tester.pump(const Duration(milliseconds: 1));
      expectPose(tester, 1, -10);
      await tester.pump(const Duration(milliseconds: 150));
      expectPose(tester, 1, _spring(-10, 0, 0.65, 320, 150));

      // And ends the turn 617 ms later, upright.
      await tester.pump(const Duration(milliseconds: 466));
      expectPose(tester, 1, _spring(-10, 0, 0.65, 320, 616));
      expect(pose(tester).degrees, isNot(0));
      await tester.pump(const Duration(milliseconds: 1));
      expectPose(tester, 1, 0);
      await tester.pumpAndSettle();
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
