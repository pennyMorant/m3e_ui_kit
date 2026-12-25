import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _stack(int index, {TextDirection direction = TextDirection.ltr}) {
  return MaterialApp(
    home: Directionality(
      textDirection: direction,
      child: M3ESpringSlideTabStack(
        currentIndex: index,
        children: [for (var i = 0; i < 3; i++) Center(child: Text('Tab $i'))],
      ),
    ),
  );
}

void main() {
  for (final (direction, entersFromRight) in [
    (TextDirection.ltr, true),
    (TextDirection.rtl, false),
  ]) {
    testWidgets('a later tab comes in from the end side (${direction.name})', (
      tester,
    ) async {
      await tester.pumpWidget(_stack(0, direction: direction));
      final center = tester.getCenter(find.text('Tab 0')).dx;

      await tester.pumpWidget(_stack(1, direction: direction));
      await tester.pump(const Duration(milliseconds: 16));
      final entering = tester.getCenter(find.text('Tab 1')).dx;
      final leaving = tester.getCenter(find.text('Tab 0')).dx;

      // In RTL the nav bar's later items are on the left, so the new tab
      // slides in from there.
      expect(entering > center, entersFromRight);
      expect(leaving < center, entersFromRight);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Tab 1')).dx, center);
    });
  }

  testWidgets('an index out of range shows the nearest tab, as KMP', (
    tester,
  ) async {
    await tester.pumpWidget(_stack(7));
    expect(find.text('Tab 2'), findsOneWidget);
    expect(find.text('Tab 0'), findsNothing);
  });
  testWidgets('the tab sliding out takes the touches on it, as in KMP', (
    tester,
  ) async {
    var behind = 0;
    var tab1 = 0;
    Widget app(int index) => MaterialApp(
      home: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => behind++,
            ),
          ),
          M3ESpringSlideTabStack(
            currentIndex: index,
            children: [
              const SizedBox.expand(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => tab1++,
                child: const SizedBox.expand(),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpWidget(app(0));
    await tester.pumpWidget(app(1));
    await tester.pump(const Duration(milliseconds: 40));
    // Mid-slide: the old tab still covers the left edge, the new one the
    // right edge.
    final size = tester.getSize(find.byType(M3ESpringSlideTabStack));
    await tester.tapAt(Offset(4, size.height / 2));
    await tester.tapAt(Offset(size.width - 4, size.height / 2));
    expect(behind, 0);
    expect(tab1, 1);
    await tester.pumpAndSettle();
  });
}
