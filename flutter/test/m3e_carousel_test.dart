// M3ECarousel against Compose's carousels: where the items are, how a flick
// ends, and what the carousel tells of itself.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/controls/m3e_carousel_keylines.dart';
import 'package:material_ui/material_ui.dart';

/// What Compose's own code gives (material3 1.5.0): where it is scrolled
/// to, the item, how much of it shows, and how far it is moved.
const List<
  ({
    String variant,
    double space,
    double spacing,
    double padding,
    double width,
    int count,
    double size,
    List<(double, int, double, double)> at,
  })
>
_compose = [
  (
    variant: 'multiBrowse',
    space: 380,
    spacing: 8,
    padding: 0,
    width: 186,
    count: 10,
    size: 186.0,
    at: [
      (0.0, 3, 10.0, -282.0),
      (129.33, 0, 68.67, 58.67),
      (129.33, 7, 10.0, -864.0),
      (258.67, 4, 25.33, -231.0),
      (388.0, 1, 10.0, 88.0),
      (388.0, 8, 10.0, -805.8),
      (517.33, 5, 40.67, -180.0),
      (646.67, 2, 10.0, 146.2),
    ],
  ),
  (
    variant: 'multiBrowse',
    space: 412,
    spacing: 8,
    padding: 16,
    width: 186,
    count: 5,
    size: 178.0,
    at: [
      (0.0, 3, 4.67, -224.67),
      (85.0, 0, 101.23, 38.39),
      (127.5, 2, 134.6, -21.7),
      (170.0, 4, 10.0, -236.4),
      (255.0, 1, 115.68, 31.16),
      (297.5, 3, 122.73, -27.64),
      (382.5, 0, 9.59, 261.32),
      (425.0, 2, 122.95, 25.48),
    ],
  ),
  (
    variant: 'hero',
    space: 380,
    spacing: 8,
    padding: 0,
    width: 0,
    count: 5,
    size: 284.0,
    at: [
      (0.0, 3, 10.0, -625.0),
      (178.67, 0, 105.33, 89.33),
      (268.0, 2, 60.05, -111.97),
      (357.33, 4, 10.0, -541.8),
      (536.0, 1, 40.0, 122.0),
      (625.33, 3, 114.65, -84.68),
      (804.0, 0, 10.0, 622.2),
      (893.33, 2, 40.0, 187.33),
    ],
  ),
  (
    variant: 'hero',
    space: 600,
    spacing: 0,
    padding: 16,
    width: 250,
    count: 10,
    size: 250.0,
    at: [
      (0.0, 3, 46.0, -298.0),
      (158.33, 0, 90.83, 82.08),
      (158.33, 7, 9.17, -1030.27),
      (316.67, 4, 28.67, -217.33),
      (475.0, 1, 46.0, 122.0),
      (475.0, 8, 10.0, -972.5),
      (633.33, 5, 39.33, -158.67),
      (791.67, 2, 35.33, 180.67),
    ],
  ),
  (
    variant: 'uncontained',
    space: 361,
    spacing: 8,
    padding: 0,
    width: 186,
    count: 5,
    size: 194.0,
    at: [
      (0.0, 3, 10.0, -273.8),
      (106.83, 0, 142.7, 25.65),
      (160.25, 2, 155.97, -19.01),
      (213.67, 4, 10.0, -263.3),
      (320.5, 1, 137.1, 28.45),
      (373.92, 3, 166.6, -13.7),
      (480.75, 0, 97.0, 324.38),
      (534.17, 2, 131.49, 31.25),
    ],
  ),
];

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
  test('the items are where Compose has them', () {
    for (final c in _compose) {
      final lines = switch (c.variant) {
        'multiBrowse' => multiBrowseKeylines(
          space: c.space,
          spacing: c.spacing,
          preferred: c.width,
          count: c.count,
          minSmall: 40,
          maxSmall: 56,
        ),
        'hero' => centeredHeroKeylines(
          space: c.space,
          spacing: c.spacing,
          preferred: c.width == 0 ? null : c.width,
          count: c.count,
          minSmall: 40,
          maxSmall: 56,
        ),
        _ => uncontainedKeylines(
          space: c.space,
          spacing: c.spacing,
          size: c.width,
        ),
      };
      final strategy = CarouselStrategy.of(
        lines,
        space: c.space,
        spacing: c.spacing,
        padding: c.padding,
        count: c.count,
      )!;
      expect(strategy.itemSize, closeTo(c.size, 0.05));
      for (final (scroll, index, size, shift) in c.at) {
        final item = strategy.itemAt(index, scroll);
        expect(item.size, closeTo(size, 0.1));
        expect(item.shift, closeTo(shift, 0.1));
      }
    }
  });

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

  testWidgets('an uncontained carousel stops anywhere', (tester) async {
    await tester.pumpWidget(
      _app(
        M3ECarousel.uncontained(
          itemWidth: 186,
          itemCount: 8,
          itemBuilder: (context, index, info) =>
              ColoredBox(color: Colors.primaries[index], child: Text('$index')),
        ),
      ),
    );
    await tester.timedDrag(
      find.byType(M3ECarousel),
      const Offset(-70, 0),
      const Duration(seconds: 2),
    );
    await tester.pumpAndSettle();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    expect(position.pixels, greaterThan(20));
    expect(position.pixels, lessThan(100));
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

  testWidgets('from right to left it starts at the right', (tester) async {
    final controller = M3ECarouselController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(_hero(controller: controller), direction: TextDirection.rtl),
    );
    final box = tester.getRect(find.byType(M3ECarousel));
    expect(_item(tester, 0).right, moreOrLessEquals(box.right, epsilon: 0.5));
    await tester.fling(find.byType(M3ECarousel), const Offset(120, 0), 3000);
    await tester.pumpAndSettle();
    expect(controller.currentItem, 1);
  });

  testWidgets('it scrolls without laying its items out again', (tester) async {
    var builds = 0;
    await tester.pumpWidget(
      _app(
        M3ECarousel.multiBrowse(
          preferredItemWidth: 186,
          itemCount: 8,
          itemBuilder: (context, index, info) {
            builds++;
            return LayoutBuilder(
              builder: (context, _) {
                builds++;
                return const SizedBox.expand();
              },
            );
          },
        ),
      ),
    );
    builds = 0;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(M3ECarousel)),
    );
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(builds, 0);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a caption can follow what shows of its item', (tester) async {
    late M3ECarouselItemInfo second;
    await tester.pumpWidget(
      _app(
        M3ECarousel.centeredHero(
          itemCount: 5,
          itemSpacing: 8,
          itemBuilder: (context, index, info) {
            if (index == 1) second = info;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    expect(second.size, 40);
    expect(second.maxSize, 284);
    expect(second.shownFraction, 0);
    expect(second.inset, 122);
    var heard = 0;
    void listen() => heard++;
    second.addListener(listen);
    await tester.fling(find.byType(M3ECarousel), const Offset(-120, 0), 3000);
    await tester.pumpAndSettle();
    second.removeListener(listen);
    expect(heard, greaterThan(0));
    expect(second.shownFraction, moreOrLessEquals(1, epsilon: 0.01));
  });

  testWidgets('the keyboard brings an item to its place', (tester) async {
    final controller = M3ECarouselController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        M3ECarousel.centeredHero(
          itemCount: 8,
          itemSpacing: 8,
          controller: controller,
          itemBuilder: (context, index, info) =>
              TextButton(onPressed: () {}, child: Text('Item $index')),
        ),
      ),
    );
    for (var index = 0; index < 4; index++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(controller.currentItem, index);
    }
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
