// M3ESwipeToDismissBox, as Compose's SwipeToDismissBox.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const Key _content = Key('content');

void main() {
  late List<M3ESwipeToDismissValue> dismissed;
  late List<(M3ESwipeToDismissValue, M3ESwipeToDismissValue)> built;
  setUp(() {
    dismissed = [];
    built = [];
  });

  Future<void> show(
    WidgetTester tester, {
    GlobalKey<M3ESwipeToDismissBoxState>? key,
    bool startToEnd = true,
    bool endToStart = true,
    bool enabled = true,
    bool collapse = false,
    bool reducedMotion = false,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: Directionality(
          textDirection: direction,
          child: Column(
            children: [
              M3ESwipeToDismissBox(
                key: key,
                onDismiss: dismissed.add,
                enableStartToEnd: startToEnd,
                enableEndToStart: endToStart,
                enabled: enabled,
                collapse: collapse,
                backgroundBuilder: (context, direction, target) {
                  built.add((direction, target));
                  return const Text('behind');
                },
                child: const SizedBox(
                  key: _content,
                  height: 60,
                  width: double.infinity,
                  child: ColoredBox(color: Colors.blue),
                ),
              ),
              const Text('next'),
            ],
          ),
        ),
      ),
    ),
  );

  double left(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_content)).dx;

  testWidgets('goes past 56 when let go slowly, and back before it', (
    tester,
  ) async {
    await show(tester);
    expect(find.text('behind'), findsNothing);
    var drag = await tester.startGesture(const Offset(400, 30));
    await drag.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(left(tester), 50);
    expect(find.text('behind'), findsOneWidget);
    expect(built.last, (
      M3ESwipeToDismissValue.startToEnd,
      M3ESwipeToDismissValue.settled,
    ));
    await tester.pump(const Duration(seconds: 1));
    await drag.up();
    await tester.pumpAndSettle();
    expect(left(tester), 0);
    expect(dismissed, isEmpty);

    drag = await tester.startGesture(const Offset(400, 30));
    await drag.moveBy(const Offset(-60, 0));
    await tester.pump();
    expect(built.last, (
      M3ESwipeToDismissValue.endToStart,
      M3ESwipeToDismissValue.endToStart,
    ));
    await tester.pump(const Duration(seconds: 1));
    await drag.up();
    await tester.pump();
    expect(dismissed, isEmpty);
    await tester.pumpAndSettle();
    expect(left(tester), -800);
    expect(dismissed, [M3ESwipeToDismissValue.endToStart]);
  });

  testWidgets('a fling goes the way it is flung', (tester) async {
    await show(tester);
    await tester.fling(find.byKey(_content), const Offset(50, 0), 800);
    await tester.pumpAndSettle();
    expect(dismissed, [M3ESwipeToDismissValue.startToEnd]);
  });

  testWidgets('a fling back brings it back', (tester) async {
    await show(tester);
    final drag = await tester.startGesture(const Offset(100, 30));
    await drag.moveBy(const Offset(300, 0));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 1; i <= 5; i++) {
      await drag.moveBy(
        const Offset(-15, 0),
        timeStamp: Duration(milliseconds: 200 + i * 10),
      );
    }
    await drag.up(timeStamp: const Duration(milliseconds: 260));
    await tester.pumpAndSettle();
    expect(left(tester), 0);
    expect(dismissed, isEmpty);
  });

  testWidgets('a direction that is off doesn\'t move', (tester) async {
    await show(tester, startToEnd: false);
    await tester.drag(find.byKey(_content), const Offset(300, 0));
    await tester.pump();
    expect(left(tester), 0);
    await show(tester, enabled: false);
    await tester.drag(find.byKey(_content), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(dismissed, isEmpty);
  });

  testWidgets('right to left, the end is on the left', (tester) async {
    await show(tester, direction: TextDirection.rtl);
    await tester.drag(find.byKey(_content), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(left(tester), -800);
    expect(dismissed, [M3ESwipeToDismissValue.startToEnd]);
  });

  testWidgets('reset() and dismiss()', (tester) async {
    final key = GlobalKey<M3ESwipeToDismissBoxState>();
    await show(tester, key: key);
    key.currentState!.dismiss(M3ESwipeToDismissValue.startToEnd);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESwipeToDismissValue.startToEnd);
    expect(dismissed, [M3ESwipeToDismissValue.startToEnd]);
    key.currentState!.reset();
    await tester.pumpAndSettle();
    expect(left(tester), 0);
    expect(key.currentState!.value, M3ESwipeToDismissValue.settled);
    // And it can go again.
    await tester.drag(find.byKey(_content), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(dismissed, hasLength(2));
  });

  testWidgets('closes up before onDismiss, and opens on reset()', (
    tester,
  ) async {
    final key = GlobalKey<M3ESwipeToDismissBoxState>();
    await show(tester, key: key, collapse: true);
    expect(tester.getTopLeft(find.text('next')).dy, 60);
    await tester.drag(find.byKey(_content), const Offset(300, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.getTopLeft(find.text('next')).dy, inExclusiveRange(0, 60));
    expect(dismissed, isEmpty);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('next')).dy, 0);
    expect(dismissed, hasLength(1));
    key.currentState!.reset();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('next')).dy, 60);
  });

  testWidgets('a tap as it slides back doesn\'t turn it round', (tester) async {
    final key = GlobalKey<M3ESwipeToDismissBoxState>();
    await show(tester, key: key);
    key.currentState!.dismiss(M3ESwipeToDismissValue.startToEnd);
    await tester.pumpAndSettle();
    dismissed.clear();
    key.currentState!.reset();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(tester), greaterThan(56));
    await tester.tapAt(const Offset(780, 30));
    await tester.pumpAndSettle();
    expect(left(tester), 0);
    expect(dismissed, isEmpty);
  });

  testWidgets('under reduced motion it goes at once', (tester) async {
    await show(tester, reducedMotion: true, collapse: true);
    await tester.drag(find.byKey(_content), const Offset(300, 0));
    await tester.pump();
    expect(dismissed, [M3ESwipeToDismissValue.startToEnd]);
    expect(tester.getTopLeft(find.text('next')).dy, 0);
  });

  testWidgets('can go while it slides', (tester) async {
    await show(tester);
    await tester.drag(find.byKey(_content), const Offset(300, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    expect(dismissed, isEmpty);
  });
}
