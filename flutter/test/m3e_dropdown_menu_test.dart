// M3EDropdownMenu, as Compose's DropdownMenuPopup, DropdownMenuGroup and
// Expressive menu items (Menu.kt, MenuDefaults, MenuPosition.kt).

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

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

  Material surface(WidgetTester tester, Finder of) => tester.widget(
    find.descendant(of: of, matching: find.byType(Material)).first,
  );
  Finder item(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(M3EDropdownMenuItem),
  );
  List<double> corners(Material material) {
    final radii = (material.shape! as M3ERoundedCornerShape).resolveRadii(
      const Rect.fromLTWH(0, 0, 200, 100),
    );
    return [radii.topLeft.x, radii.bottomLeft.x];
  }

  group('look', () {
    testWidgets('sizes: 48dp slots, 44dp items, 112 to 280 wide', (
      tester,
    ) async {
      await show(tester, [
        items(['A', 'B']),
      ]);
      final menuBox = tester.getRect(find.byType(M3EDropdownMenuGroup));
      expect(menuBox.size, const Size(112 + 8, 2 + 48 + 48 + 2));
      expect(
        tester
            .getSize(
              find
                  .descendant(of: item('A'), matching: find.byType(Material))
                  .first,
            )
            .height,
        44,
      );

      await tester.pumpWidget(const SizedBox());
      await show(tester, [
        items(['A' * 200]),
      ]);
      expect(tester.getSize(find.byType(M3EDropdownMenuGroup)).width, 280 + 8);
    });

    testWidgets('corners come from the place in the menu and the group', (
      tester,
    ) async {
      await show(tester, [
        items(['A', 'B', 'C']),
        items(['D']),
        items(['E', 'F']),
      ]);
      final groups = find.byType(M3EDropdownMenuGroup);
      expect(corners(surface(tester, groups.at(0))), [16, 8]);
      expect(corners(surface(tester, groups.at(1))), [8, 8]);
      expect(corners(surface(tester, groups.at(2))), [8, 16]);
      expect(corners(surface(tester, item('A'))), [12, 4]);
      expect(corners(surface(tester, item('B'))), [4, 4]);
      expect(corners(surface(tester, item('C'))), [4, 12]);
      expect(corners(surface(tester, item('D'))), [4, 4]);
      expect(
        tester.getRect(groups.at(1)).top - tester.getRect(groups.at(0)).bottom,
        2,
      );
    });

    testWidgets('colours, standard and vibrant', (tester) async {
      List<Widget> groups() => [
        M3EDropdownMenuGroup(
          children: [
            M3EDropdownMenuItem.selectable(
              selected: true,
              onPressed: () {},
              child: const Text('On'),
            ),
            const M3EDropdownMenuItem(onPressed: null, child: Text('Off')),
          ],
        ),
      ];
      Color? text(String label) =>
          DefaultTextStyle.of(tester.element(find.text(label))).style.color;
      final card = find.byType(M3EDropdownMenuGroup);

      await show(tester, groups());
      expect(surface(tester, card).color, _cs.surfaceContainerLow);
      expect(surface(tester, card).elevation, 3);
      expect(surface(tester, item('On')).color, _cs.tertiaryContainer);
      expect(corners(surface(tester, item('On'))), [12, 12]);
      expect(text('On'), _cs.onTertiaryContainer);
      expect(text('Off'), _cs.onSurface.withValues(alpha: 0.38));

      await tester.pumpWidget(const SizedBox());
      await show(tester, groups(), vibrant: true);
      expect(surface(tester, card).color, _cs.tertiaryContainer);
      expect(surface(tester, item('On')).color, _cs.tertiary);
      expect(text('On'), _cs.onTertiary);
    });

    testWidgets('a check mark opens as the item is checked', (tester) async {
      Widget checkable(bool checked) => M3EDropdownMenuItem.checkable(
        checked: checked,
        onCheckedChange: (_) {},
        checkedLeadingIcon: const Icon(Icons.check),
        child: const Text('A'),
      );
      await show(tester, [
        M3EDropdownMenuGroup(children: [checkable(false)]),
      ]);
      final off = tester.getRect(find.text('A')).left;
      await show(tester, [
        M3EDropdownMenuGroup(children: [checkable(true)]),
      ]);
      expect(tester.getRect(find.text('A')).left - off, 20);
    });

    testWidgets('a group a mouse has left draws its corners in', (
      tester,
    ) async {
      await show(tester, [
        items(['A']),
      ]);
      final card = find.byType(M3EDropdownMenuGroup);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(card));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(corners(surface(tester, card)), [16, 16]);
      await mouse.moveTo(const Offset(790, 590));
      await tester.pumpAndSettle();
      expect(corners(surface(tester, card)), [8, 8]);
    });
  });

  group('position', () {
    Rect card(WidgetTester tester) =>
        tester.getRect(find.byType(M3EDropdownMenuGroup));
    Rect anchor(WidgetTester tester) => tester.getRect(find.byKey(_anchor));
    final ab = ['A', 'B'];

    testWidgets('below, start edges in line, mirrored right to left', (
      tester,
    ) async {
      await show(tester, [items(ab)], offset: const Offset(4, 6));
      expect(
        card(tester).topLeft,
        anchor(tester).bottomLeft + const Offset(4, 6),
      );
      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        [items(ab)],
        alignment: Alignment.topRight,
        direction: TextDirection.rtl,
        offset: const Offset(4, 6),
      );
      expect(
        card(tester).topRight,
        anchor(tester).bottomRight + const Offset(-4, 6),
      );
    });

    testWidgets('each side of the anchor', (tester) async {
      Future<(Rect, Rect)> at(M3EMenuAnchorPosition position) async {
        await tester.pumpWidget(const SizedBox());
        await show(
          tester,
          [items(ab)],
          alignment: Alignment.center,
          position: position,
        );
        return (card(tester), anchor(tester));
      }

      var (menu, box) = await at(M3EMenuAnchorPosition.above);
      expect(menu.bottomLeft, box.topLeft);
      (menu, box) = await at(M3EMenuAnchorPosition.start);
      expect(menu.topRight, box.topLeft);
      (menu, box) = await at(M3EMenuAnchorPosition.end);
      expect(menu.topLeft, box.topRight);
    });

    testWidgets('goes to the other side when there is no room', (tester) async {
      await show(tester, [
        items(['A', 'B', 'C']),
      ], alignment: Alignment.bottomRight);
      expect(card(tester).bottom, anchor(tester).top);
    });

    testWidgets('scrolls when taller than the screen less 48dp at each end', (
      tester,
    ) async {
      await show(tester, [
        items([for (var i = 0; i < 30; i++) 'Item $i']),
      ]);
      final view = tester.getRect(find.byType(SingleChildScrollView));
      expect((view.top, view.bottom), (48, 600 - 48));
      expect(find.text('Item 29').hitTestable(), findsNothing);
      await tester.drag(find.text('Item 3'), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(find.text('Item 29').hitTestable(), findsOneWidget);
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

    testWidgets('grows from 80% at its anchor; at once under reduced motion', (
      tester,
    ) async {
      await show(tester, [
        items(['A']),
      ], open: false);
      menu.open();
      await tester.pump();
      final card = find.byType(M3EDropdownMenuGroup);
      final anchor = tester.getRect(find.byKey(_anchor));
      // The full width is 120; its top stays at the anchor.
      expect(tester.getRect(card).width, closeTo(96, 0.01));
      expect(tester.getRect(card).top, closeTo(anchor.bottom, 0.01));
      await tester.pumpAndSettle();
      expect(tester.getRect(card).width, 120);
      // Opened again while it closes, it comes back.
      menu.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      menu.open();
      await tester.pumpAndSettle();
      expect(tester.getRect(card).width, 120);

      await tester.pumpWidget(const SizedBox());
      await show(
        tester,
        [
          items(['A']),
        ],
        reducedMotion: true,
        open: false,
      );
      menu.open();
      await tester.pump();
      expect(tester.getRect(card).width, 120);
      menu.close();
      await tester.pump();
      await tester.pump();
      expect(card, findsNothing);
    });

    testWidgets('goes with its anchor while open', (tester) async {
      await show(tester, [
        items(['A']),
      ]);
      menu.close();
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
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
