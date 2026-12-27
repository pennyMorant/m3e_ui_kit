// M3ERichTooltip, as Compose's TooltipBox with a RichTooltip (Tooltip.kt).

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);

void main() {
  late int actions;
  late GlobalKey<M3ERichTooltipState> key;
  setUp(() {
    actions = 0;
    key = GlobalKey<M3ERichTooltipState>();
  });

  const anchor = Key('anchor');
  final card = find
      .ancestor(of: find.text('Text'), matching: find.byType(Material))
      .first;

  Future<void> show(
    WidgetTester tester, {
    bool persistent = false,
    bool title = true,
    bool action = false,
    bool caret = false,
    M3ETooltipPosition position = M3ETooltipPosition.above,
    Alignment alignment = Alignment.center,
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: _theme,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Align(
        alignment: alignment,
        child: M3ERichTooltip(
          key: key,
          title: title ? const Text('Title') : null,
          text: const Text('Text'),
          action: action
              ? TextButton(
                  onPressed: () => actions++,
                  child: const Text('Action'),
                )
              : null,
          persistent: persistent,
          caret: caret,
          position: position,
          child: const SizedBox(
            key: anchor,
            width: 60,
            height: 40,
            child: ColoredBox(color: Colors.blue),
          ),
        ),
      ),
    ),
  );

  testWidgets('shows on a long press, for 1.5 seconds after', (tester) async {
    await show(tester);
    await tester.longPress(find.byKey(anchor));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Title'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsNothing);
  });

  testWidgets('a persistent one stays until a tap elsewhere', (tester) async {
    await show(tester, persistent: true, action: true);
    await tester.longPress(find.byKey(anchor));
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsOneWidget);
    // Its action doesn't close it.
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(actions, 1);
    expect(find.text('Text'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsNothing);
  });

  testWidgets('the escape key closes it, and hide()', (tester) async {
    await show(tester, persistent: true);
    key.currentState!.show();
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsNothing);
    key.currentState!.show();
    await tester.pumpAndSettle();
    key.currentState!.hide();
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsNothing);
  });

  testWidgets('shows under a mouse', (tester) async {
    await show(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byKey(anchor)));
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsOneWidget);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(find.text('Text'), findsNothing);
  });

  testWidgets('is Compose\'s card, 4 from its child', (tester) async {
    await show(tester);
    key.currentState!.show();
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byKey(anchor));
    final rect = tester.getRect(card);
    expect(rect.bottom, box.top - 4);
    expect(rect.center.dx, moreOrLessEquals(box.center.dx));
    final material = tester.widget<Material>(card);
    expect(material.color, isSameColorAs(_theme.colorScheme.surfaceContainer));
    expect(material.elevation, 3);
    expect(tester.getTopLeft(find.text('Text')).dx, rect.left + 16);
    final style = DefaultTextStyle.of(tester.element(find.text('Title'))).style;
    expect(style.fontSize, 14);
    expect(style.color, isSameColorAs(_theme.colorScheme.onSurfaceVariant));
  });

  testWidgets('takes the other side when there is no room', (tester) async {
    Future<(Rect, Rect)> placed(
      M3ETooltipPosition position,
      Alignment alignment, [
      TextDirection direction = TextDirection.ltr,
    ]) async {
      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        position: position,
        alignment: alignment,
        direction: direction,
        caret: true,
      );
      key.currentState!.show();
      await tester.pumpAndSettle();
      return (tester.getRect(card), tester.getRect(find.byKey(anchor)));
    }

    var (tip, box) = await placed(
      M3ETooltipPosition.above,
      Alignment.topCenter,
    );
    expect(tip.top, box.bottom + 4);
    (tip, box) = await placed(M3ETooltipPosition.below, Alignment.bottomCenter);
    expect(tip.bottom, box.top - 4);
    (tip, box) = await placed(M3ETooltipPosition.left, Alignment.centerLeft);
    expect(tip.left, box.right + 4);
    (tip, box) = await placed(M3ETooltipPosition.end, Alignment.centerRight);
    expect(tip.right, box.left - 4);
    (tip, box) = await placed(
      M3ETooltipPosition.start,
      Alignment.center,
      TextDirection.rtl,
    );
    expect(tip.left, box.right + 4);
    // Never past the window's edge.
    (tip, box) = await placed(M3ETooltipPosition.above, Alignment.centerLeft);
    expect(tip.left, 0);
  });

  testWidgets('the caret points at the child', (tester) async {
    await show(tester, caret: true, alignment: const Alignment(0, 0.5));
    key.currentState!.show();
    await tester.pumpAndSettle();
    final shape = tester.widget<Material>(card).shape!;
    final rect = Offset.zero & tester.getSize(card);
    final path = shape.getOuterPath(rect);
    expect(path.contains(rect.bottomCenter + const Offset(0, 6)), isTrue);
    expect(path.contains(rect.topCenter - const Offset(0, 6)), isFalse);
  });

  testWidgets('holds large text', (tester) async {
    await show(tester, action: true, textScale: 2);
    key.currentState!.show();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('Title')).dy,
      greaterThanOrEqualTo(tester.getTopLeft(card).dy),
    );
    expect(
      tester.getTopLeft(find.text('Text')).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.text('Title')).dy - 1),
    );
  });

  testWidgets('can go while it shows', (tester) async {
    await show(tester, persistent: true, caret: true);
    key.currentState!.show();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
