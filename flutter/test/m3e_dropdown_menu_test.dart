// M3EDropdownMenu, as Compose's DropdownMenuPopup, DropdownMenuGroup and
// Expressive menu items (Menu.kt, MenuDefaults, MenuPosition.kt).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
const Key _anchor = Key('anchor');

void main() {
  late MenuController menu;
  setUp(() => menu = MenuController());

  Future<void> show(
    WidgetTester tester,
    List<Widget> groups, {
    Alignment alignment = Alignment.topLeft,
    M3EMenuAnchorPosition position = M3EMenuAnchorPosition.below,
    Offset offset = Offset.zero,
    bool vibrant = false,
    bool reducedMotion = false,
    TextDirection direction = TextDirection.ltr,
    VoidCallback? onOpen,
    VoidCallback? onClose,
    VoidCallback? onBehind,
    bool open = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducedMotion),
          child: Directionality(textDirection: direction, child: child!),
        ),
        home: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onBehind,
          child: Padding(
            padding: const EdgeInsets.all(100),
            child: Align(
              alignment: alignment,
              child: M3EDropdownMenu(
                controller: menu,
                groups: groups,
                position: position,
                offset: offset,
                vibrant: vibrant,
                onOpen: onOpen,
                onClose: onClose,
                child: const SizedBox(key: _anchor, width: 100, height: 40),
              ),
            ),
          ),
        ),
      ),
    );
    if (!open) return;
    menu.open();
    await tester.pumpAndSettle();
  }

  M3EDropdownMenuGroup items(List<String> labels) => M3EDropdownMenuGroup(
    children: [
      for (final label in labels)
        M3EDropdownMenuItem(onPressed: () {}, child: Text(label)),
    ],
  );

  group('position', () {
    Rect card(WidgetTester tester) =>
        tester.getRect(find.byType(M3EDropdownMenuGroup));
    Rect anchor(WidgetTester tester) => tester.getRect(find.byKey(_anchor));

    testWidgets('goes to the other side when there is no room', (tester) async {
      await show(tester, [
        items(['A', 'B', 'C']),
      ], alignment: Alignment.bottomRight);
      expect(card(tester).bottom, anchor(tester).top);
    });
  });

  group('behaviour', () {
    testWidgets('an item closes the menu, and a checkable one does not', (
      tester,
    ) async {
      final calls = <Object>[];
      await show(
        tester,
        [
          M3EDropdownMenuGroup(
            children: [
              M3EDropdownMenuItem.checkable(
                checked: false,
                onCheckedChange: calls.add,
                child: const Text('Check'),
              ),
              M3EDropdownMenuItem(
                onPressed: () => calls.add('go'),
                child: const Text('Go'),
              ),
            ],
          ),
        ],
        onOpen: () => calls.add('open'),
        onClose: () => calls.add('close'),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.text('Go'), findsOneWidget);
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(find.text('Go'), findsNothing);
      expect(menu.isOpen, isFalse);
      expect(calls, ['open', true, 'close', 'go']);
    });

    testWidgets('a tap outside closes it and does no more', (tester) async {
      var behind = 0;
      await show(tester, [
        items(['A']),
      ], onBehind: () => behind++);
      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(behind, 0);
      await tester.tapAt(const Offset(700, 500));
      expect(behind, 1);
    });

    testWidgets('back closes it and stays on the page', (tester) async {
      await show(tester, [
        items(['A']),
      ]);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(find.byKey(_anchor), findsOneWidget);
    });

    testWidgets('keys: arrows move, enter picks, escape closes', (
      tester,
    ) async {
      final picked = <String>[];
      List<Widget> groups() => [
        M3EDropdownMenuGroup(
          children: [
            for (final label in ['A', 'B'])
              M3EDropdownMenuItem(
                onPressed: () => picked.add(label),
                child: Text(label),
              ),
          ],
        ),
      ];
      await show(tester, groups());
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(picked, ['B']);
      menu.open();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
    });

    testWidgets('says what its items are to assistive tech', (tester) async {
      final handle = tester.ensureSemantics();
      await show(tester, [
        M3EDropdownMenuGroup(
          children: [
            const M3EDropdownMenuLabel(child: Text('Label')),
            M3EDropdownMenuItem(onPressed: () {}, child: const Text('Go')),
            M3EDropdownMenuItem.selectable(
              selected: true,
              onPressed: () {},
              child: const Text('Pick'),
            ),
            M3EDropdownMenuItem.checkable(
              checked: true,
              onCheckedChange: null,
              child: const Text('Check'),
            ),
          ],
        ),
      ]);
      expect(
        tester.getSemantics(find.text('Label')),
        isSemantics(label: 'Label', isHeader: true),
      );
      expect(
        tester.getSemantics(find.text('Go')),
        isSemantics(label: 'Go', isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Pick')),
        isSemantics(
          label: 'Pick',
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Check')),
        isSemantics(label: 'Check', isChecked: true, isEnabled: false),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });
}
