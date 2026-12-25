// Renders each example of doc_snippets_primitives.dart and works it once,
// so the guide shows code that compiles and does what the text says.
//
// The pulse never settles, so the examples are pumped for fixed times
// rather than settled.

import 'package:flutter/rendering.dart' show SemanticsRole;
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_primitives.dart' as snippets;

Future<void> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _showBuilt(
  WidgetTester tester,
  Widget Function(BuildContext context) build,
) => _show(tester, Builder(builder: build));

void main() {
  setUp(M3EHaptics.resetThrottle);

  group('figures and charts', () {
    testWidgets('ring progress', (tester) async {
      final handle = tester.ensureSemantics();
      await _showBuilt(tester, snippets.ringProgressSnippet);
      expect(find.text('62%'), findsOneWidget);
      final ring = tester.getSemantics(
        find.descendant(
          of: find.byType(M3EAnimatedRingProgress),
          matching: find.byType(CustomPaint),
        ),
      );
      expect(ring.getSemanticsData().role, SemanticsRole.progressBar);
      expect(ring.value, '62%');
      handle.dispose();
    });

    testWidgets('stat bento', (tester) async {
      var opened = 0;
      await _show(tester, snippets.statBentoSnippet(() => opened++));
      expect(find.byType(M3EStatBentoCard), findsNWidgets(2));
      expect(find.text('+12%'), findsOneWidget);
      // The two cards share the row.
      expect(
        tester.getSize(find.byType(M3EStatBentoCard).first).width,
        tester.getSize(find.byType(M3EStatBentoCard).last).width,
      );
      await tester.tap(find.text('Spent'));
      await tester.tap(find.text('Saved'));
      expect(opened, 1);
    });

    testWidgets('capsule bar chart', (tester) async {
      await _show(tester, const snippets.CapsuleBarChartDemo());
      // Wednesday, the last day, is selected first.
      expect(find.bySemanticsLabel(r'Wed, $45'), findsOneWidget);
      await tester.tap(find.text('Mon'));
      await tester.pump(const Duration(seconds: 1));
      expect(
        tester
            .widget<M3ECapsuleBarChart>(find.byType(M3ECapsuleBarChart))
            .selectedIndex,
        0,
      );
      expect(find.text(r'$32'), findsOneWidget);
    });

    testWidgets('pressable card', (tester) async {
      var opened = 0;
      await _showBuilt(
        tester,
        (context) => snippets.pressableCardSnippet(context, () => opened++),
      );
      await tester.tap(find.text('Budget'));
      expect(opened, 1);
    });
  });

  group('loading and motion', () {
    testWidgets('pulse box', (tester) async {
      await _show(tester, snippets.pulseBoxSnippet());
      expect(
        tester.getSize(find.byType(M3EPulseBox)),
        Size(tester.getSize(find.byType(Scaffold)).width, 72),
      );
    });

    testWidgets('staggered entrance', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(useDynamicColor: false),
          home: Scaffold(body: snippets.staggeredEntranceSnippet()),
        ),
      );
      expect(find.byType(M3EStaggeredEntrance), findsNWidgets(3));
      await tester.pumpAndSettle();
      for (final entry in ['Coffee', 'Bus', 'Lunch']) {
        final fade = tester.widget<FadeTransition>(
          find
              .ancestor(
                of: find.text(entry),
                matching: find.byType(FadeTransition),
              )
              .first,
        );
        expect(fade.opacity.value, 1, reason: entry);
      }
    });
  });
}
