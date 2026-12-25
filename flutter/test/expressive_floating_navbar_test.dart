import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _items = [
  ExpressiveNavBarDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_filled,
    label: 'Home',
  ),
  ExpressiveNavBarDestination(
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore,
    label: 'Explore',
  ),
  ExpressiveNavBarDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

Future<void> _pumpBar(
  WidgetTester tester, {
  required int currentIndex,
  required List<int> selections,
  List<int?>? previews,
  TextDirection direction = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(),
      home: Directionality(
        textDirection: direction,
        child: Scaffold(
          body: Center(
            child: ExpressiveFloatingNavBar(
              currentIndex: currentIndex,
              destinations: _items,
              onDestinationSelected: selections.add,
              onPreviewIndexChanged: previews?.add,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a cancelled drag snaps back without selecting, as in KMP', (
    tester,
  ) async {
    final selections = <int>[];
    await _pumpBar(tester, currentIndex: 0, selections: selections);

    final rect = tester.getRect(find.byType(ExpressiveFloatingNavBar));
    final gesture = await tester.startGesture(
      Offset(rect.left + 32, rect.center.dy),
    );
    await gesture.moveTo(Offset(rect.right - 24, rect.center.dy));
    await tester.pump();
    // The system takes the gesture (a dialog opens, say).
    await gesture.cancel();
    await tester.pumpAndSettle();

    expect(selections, isEmpty);
  });

  for (final (direction, dx) in [
    (TextDirection.ltr, -50.0),
    (TextDirection.rtl, 50.0),
  ]) {
    testWidgets('a fast flick toward the first destination selects it '
        '(${direction.name})', (tester) async {
      final selections = <int>[];
      final previews = <int?>[];
      await _pumpBar(
        tester,
        currentIndex: 1,
        selections: selections,
        previews: previews,
        direction: direction,
      );

      // A short, fast flick on the selected pill, past the touch slop, the
      // 8dp travel and 450 px/s, but not past the midpoint to the next
      // destination. The first destination is on the left in LTR and on the
      // right in RTL.
      await tester.flingFrom(
        tester.getCenter(find.text('Explore')),
        Offset(dx, 0),
        1500,
      );
      await tester.pumpAndSettle();

      expect(previews, [null], reason: 'the pill never neared another item');
      expect(selections, [0], reason: 'the flick advanced one');
    });
  }

  testWidgets('an item reads its label once and can be tapped', (tester) async {
    final semantics = tester.ensureSemantics();
    final selections = <int>[];
    await _pumpBar(tester, currentIndex: 0, selections: selections);

    // The selected item shows its label; the tooltip says it too.
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel('Home'));
    expect(node.label, 'Home');
    expect(node.tooltip, isEmpty);
    expect(
      node,
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );

    tester.semantics.tap(find.semantics.byLabel('Explore'));
    await tester.pumpAndSettle();
    expect(selections, [1]);
    semantics.dispose();
  });

  testWidgets('the tooltip\'s long-press feedback follows M3EHaptics', (
    tester,
  ) async {
    addTearDown(() => M3EHaptics.enabled = true);
    M3EHaptics.enabled = false;
    await _pumpBar(tester, currentIndex: 0, selections: []);
    for (final tooltip in tester.widgetList<Tooltip>(find.byType(Tooltip))) {
      expect(tooltip.enableFeedback, isFalse);
    }
  });

  testWidgets('the label grows from the start side in RTL', (tester) async {
    await _pumpBar(
      tester,
      currentIndex: 0,
      selections: [],
      direction: TextDirection.rtl,
    );
    final icon = tester.getRect(find.byIcon(Icons.home_filled));
    final label = tester.getRect(find.text('Home'));
    // In RTL the label sits 8 to the left of the icon.
    expect(icon.left - label.right, closeTo(8, 0.5));
  });
}
