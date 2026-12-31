// M3ECarousel: how a flick ends, taps, its controller, and what the carousel
// tells of itself.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(
  Widget carousel, {
  double width = 380,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Directionality(
    textDirection: direction,
    child: Center(
      child: SizedBox(width: width, height: 200, child: carousel),
    ),
  ),
);

M3ECarousel _hero({
  int count = 8,
  M3ECarouselController? controller,
  ValueChanged<int>? onItemChanged,
  ValueChanged<int>? onTap,
}) => M3ECarousel.centeredHero(
  itemCount: count,
  itemSpacing: 8,
  controller: controller,
  onItemChanged: onItemChanged,
  semanticLabel: 'Albums',
  itemBuilder: (context, index, info) => GestureDetector(
    onTap: () => onTap?.call(index),
    child: ColoredBox(
      color: Colors.primaries[index],
      child: Text('Item $index', key: ValueKey('item $index')),
    ),
  ),
);

/// Where item [index] is painted: its full size, some of it masked.
Rect _item(WidgetTester tester, int index) => tester.getRect(
  find
      .ancestor(
        of: find.byKey(ValueKey('item $index')),
        matching: find.byType(ColoredBox),
      )
      .first,
);

void main() {
  testWidgets('a flick goes to the next item, and a slow drag back', (
    tester,
  ) async {
    final changes = <int>[];
    final controller = M3ECarouselController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(_hero(controller: controller, onItemChanged: changes.add)),
    );
    final start = _item(tester, 0).left;
    // The hero at the start: 284 of it, then 40 and 40.
    expect(_item(tester, 0).width, 284);

    await tester.fling(find.byType(M3ECarousel), const Offset(-120, 0), 3000);
    await tester.pumpAndSettle();
    expect(controller.currentItem, 1);
    // Between two small ones, as wide.
    expect(_item(tester, 1).left, moreOrLessEquals(start + 48, epsilon: 0.5));

    await tester.timedDrag(
      find.byType(M3ECarousel),
      const Offset(-40, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(controller.currentItem, 1);
    expect(changes, [1]);
  });

  testWidgets('a tap is for the item that shows there', (tester) async {
    final tapped = <int>[];
    await tester.pumpWidget(_app(_hero(onTap: tapped.add)));
    final box = tester.getRect(find.byType(M3ECarousel));
    // On each of the small ones: the full size of the first reaches over
    // the second.
    await tester.tapAt(Offset(box.right - 20, box.center.dy));
    await tester.tapAt(Offset(box.right - 68, box.center.dy));
    await tester.tapAt(Offset(box.left + 100, box.center.dy));
    expect(tapped, [2, 1, 0]);
  });

  testWidgets('the controller goes to an item, also with less motion', (
    tester,
  ) async {
    final controller = M3ECarouselController(initialItem: 3);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(_hero(controller: controller)));
    final left = tester.getRect(find.byType(M3ECarousel)).left;
    expect(_item(tester, 3).left, moreOrLessEquals(left + 48, epsilon: 0.5));

    final done = controller.animateToItem(7);
    await tester.pumpAndSettle();
    await done;
    expect(controller.currentItem, 7);
    // The last is at the end, whole.
    expect(
      _item(tester, 7).right,
      moreOrLessEquals(
        tester.getRect(find.byType(M3ECarousel)).right,
        epsilon: 0.5,
      ),
    );

    controller.jumpToItem(0);
    await tester.pump();
    expect(controller.currentItem, 0);
    expect(_item(tester, 0).left, left);
  });

  testWidgets('it stays with its item as its width and its items change', (
    tester,
  ) async {
    final controller = M3ECarouselController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(_hero(controller: controller)));
    controller.jumpToItem(4);
    await tester.pump();

    await tester.pumpWidget(_app(_hero(controller: controller), width: 300));
    var box = tester.getRect(find.byType(M3ECarousel));
    expect(
      _item(tester, 4).left,
      moreOrLessEquals(box.left + 48, epsilon: 0.5),
    );

    await tester.pumpWidget(
      _app(_hero(controller: controller, count: 3), width: 300),
    );
    box = tester.getRect(find.byType(M3ECarousel));
    expect(controller.currentItem, 2);
    expect(_item(tester, 2).right, moreOrLessEquals(box.right, epsilon: 0.5));

    await tester.pumpWidget(_app(_hero(controller: controller, count: 0)));
    expect(find.text('Item 0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screen reader finds the carousel and the items in sight', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(_hero()));
    expect(find.bySemanticsLabel('Albums'), findsOneWidget);
    expect(find.bySemanticsLabel('Item 0'), findsOneWidget);
    handle.dispose();
  });
}
