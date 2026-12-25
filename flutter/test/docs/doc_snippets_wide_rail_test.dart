// Renders each example of doc_snippets_wide_rail.dart and works it once,
// so the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_wide_rail.dart' as snippets;

Widget _app(Widget body) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(body: body),
);

double _railWidth(WidgetTester tester) =>
    tester.getSize(find.byType(M3EWideNavigationRail)).width;

void main() {
  testWidgets('wide navigation rail', (tester) async {
    await tester.pumpWidget(_app(const snippets.WideNavigationRailDemo()));
    expect(_railWidth(tester), 96);
    expect(find.byType(M3EWideNavigationRailItem), findsNWidgets(3));

    await tester.tap(find.byTooltip('Expand rail'));
    await tester.pumpAndSettle();
    expect(_railWidth(tester), greaterThanOrEqualTo(220));
    expect(find.byTooltip('Collapse rail'), findsOneWidget);

    await tester.tap(find.text('Search').first);
    await tester.pumpAndSettle();
    // The page shows the selected destination.
    expect(find.text('Search'), findsNWidgets(2));
    expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
  });

  testWidgets('modal wide navigation rail', (tester) async {
    await tester.pumpWidget(_app(const snippets.ModalWideNavigationRailDemo()));
    final pageLeft = tester.getTopLeft(find.text('Home').last).dx;

    await tester.tap(find.byTooltip('Expand rail'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Close rail'), findsOneWidget);
    // The page stays where it was.
    expect(tester.getTopLeft(find.text('Home').last).dx, pageLeft);

    // A tap on the scrim collapses it.
    await tester.tapAt(const Offset(700, 300));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Close rail'), findsNothing);

    // Choosing a destination selects it and collapses the rail.
    await tester.tap(find.byTooltip('Expand rail'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Close rail'), findsNothing);
    expect(find.text('Settings'), findsNWidgets(2));
  });

  testWidgets('dismissible modal wide navigation rail', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: const snippets.DismissibleModalWideNavigationRailDemo(),
      ),
    );
    expect(find.byType(M3EWideNavigationRailItem), findsNothing);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    expect(find.byType(M3EWideNavigationRailItem), findsNWidgets(3));

    // Swiped towards its edge, it slides out and collapses.
    await tester.fling(find.text('Search'), const Offset(-150, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.byType(M3EWideNavigationRailItem), findsNothing);

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(M3EWideNavigationRailItem), findsNothing);
    // The app bar's title and the page.
    expect(find.text('Settings'), findsNWidgets(2));
  });
}
