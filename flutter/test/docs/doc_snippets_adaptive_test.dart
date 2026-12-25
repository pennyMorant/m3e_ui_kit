// Renders each example of doc_snippets_adaptive.dart and works it once, so
// the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_adaptive.dart' as snippets;

const _destinations = [
  M3ENavDestination(icon: Icons.home_outlined, label: 'Home'),
  M3ENavDestination(icon: Icons.bar_chart, label: 'Stats'),
];

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: const snippets.NavigationSuiteDemo(destinations: _destinations),
    ),
  );
}

void main() {
  testWidgets('navigation suite: the floating bar on a phone', (tester) async {
    await _pump(tester, const Size(412, 915));
    expect(find.byType(M3EShellNavBar), findsOneWidget);
    expect(find.text('Home'), findsWidgets);

    await tester.tap(find.byTooltip('Stats'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(Padding), matching: find.text('Stats')),
      findsWidgets,
    );
    expect(
      tester.widget<M3EShellNavBar>(find.byType(M3EShellNavBar)).currentIndex,
      1,
    );
  });

  testWidgets('navigation suite: the rail on a tablet', (tester) async {
    await _pump(tester, const Size(1280, 800));
    expect(find.byType(M3EWideNavigationRail), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    final items = tester.widgetList<M3EWideNavigationRailItem>(
      find.byType(M3EWideNavigationRailItem),
    );
    expect([for (final item in items) item.selected], [false, true]);
  });
}
