// M3ERichTooltip, as Compose's TooltipBox with a RichTooltip (Tooltip.kt).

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

  testWidgets('can go while it shows', (tester) async {
    await show(tester, persistent: true, caret: true);
    key.currentState!.show();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
