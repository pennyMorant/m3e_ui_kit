// M3ESpringSlideTabStack keeps its tabs, and the scalloped badge holds still
// under reduced motion, as in the KMP kit.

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

void main() {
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

    testWidgets('holds still with reduced motion on', (tester) async {
      const tabs = [SizedBox(), badge];
      await tester.pumpWidget(_stack(0, tabs, reduced: true));
      await tester.pumpWidget(_stack(1, tabs, reduced: true));
      expectPose(tester, 1, 0);
      // The app applies its first focus change a frame later.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });
}
