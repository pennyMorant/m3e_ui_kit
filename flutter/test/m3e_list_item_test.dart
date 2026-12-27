// M3EListItem and M3ESegmentedListItem, as Compose's ListItem and
// SegmentedListItem (ListItem.kt, ListItemDefaults.kt).

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
ColorScheme get _cs => _theme.colorScheme;

Widget _app(
  Widget item, {
  TextDirection direction = TextDirection.ltr,
  bool reducedMotion = false,
}) => MaterialApp(
  theme: _theme,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
    child: child!,
  ),
  home: Directionality(
    textDirection: direction,
    child: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, child: item),
      ),
    ),
  ),
);

Material _surface(WidgetTester tester, [Finder? item]) => tester.widget(
  find
      .descendant(
        of: item ?? find.byType(M3EListItem),
        matching: find.byType(Material),
      )
      .first,
);

/// The top start corner's radius.
double _corner(WidgetTester tester) =>
    (_surface(tester).shape! as M3ERoundedCornerShape)
        .resolveRadii(tester.getRect(find.byType(M3EListItem)))
        .topLeft
        .x;

Color? _textColor(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

void main() {
  group('layout', () {
    testWidgets('is 56, 72 or 88 tall by its lines', (tester) async {
      Future<double> height(Widget item) async {
        await tester.pumpWidget(_app(item));
        return tester.getSize(find.byType(M3EListItem)).height;
      }

      expect(await height(const M3EListItem(content: Text('A'))), 56);
      expect(
        await height(
          const M3EListItem(supporting: Text('B'), content: Text('A')),
        ),
        72,
      );
      expect(
        await height(
          const M3EListItem(overline: Text('B'), content: Text('A')),
        ),
        72,
      );
      expect(
        await height(
          const M3EListItem(
            overline: Text('C'),
            supporting: Text('B'),
            content: Text('A'),
          ),
        ),
        88,
      );
      // Supporting text of two lines counts as two.
      expect(
        await height(
          const M3EListItem(supporting: Text('B\nB'), content: Text('A')),
        ),
        88,
      );
    });

    testWidgets('places its parts, mirrored right to left', (tester) async {
      const item = M3EListItem(
        leading: Icon(Icons.star),
        trailing: Icon(Icons.check),
        overline: Text('Over'),
        supporting: Text('Under'),
        content: Text('Head'),
      );
      await tester.pumpWidget(_app(item));
      Rect icon(IconData data) => tester.getRect(find.byIcon(data));
      expect(icon(Icons.star).left, 16);
      expect(icon(Icons.check).right, 400 - 16);
      expect(tester.getRect(find.text('Head')).left, 16 + 24 + 12);
      expect(
        tester.getRect(find.text('Over')).bottom,
        tester.getRect(find.text('Head')).top,
      );
      expect(
        tester.getRect(find.text('Head')).bottom,
        tester.getRect(find.text('Under')).top,
      );
      // Three lines: the sides are at the top.
      expect(icon(Icons.star).top, 10);

      await tester.pumpWidget(_app(item, direction: TextDirection.rtl));
      expect(icon(Icons.star).right, 400 - 16);
      expect(icon(Icons.check).left, 16);
    });

    testWidgets('a control takes the size it is drawn in', (tester) async {
      await tester.pumpWidget(
        _app(
          M3EListItem.checkable(
            checked: true,
            onCheckedChange: (_) {},
            leading: Checkbox(value: true, onChanged: (_) {}),
            trailing: SizedBox(
              height: 32,
              child: Switch(value: true, onChanged: (_) {}),
            ),
            content: const Text('A'),
          ),
        ),
      );
      expect(tester.getSize(find.byType(Checkbox)), const Size.square(24));
      expect(tester.getSize(find.byType(Switch)), const Size(52, 32));
      expect(tester.getSize(find.byType(M3EListItem)).height, 56);
    });
  });

  group('colours', () {
    testWidgets('by state', (tester) async {
      Widget item({
        bool selected = false,
        bool enabled = true,
        bool dragged = false,
      }) => _app(
        M3EListItem.selectable(
          selected: selected,
          enabled: enabled,
          dragged: dragged,
          onPressed: () {},
          leading: const Icon(Icons.star),
          supporting: const Text('Under'),
          content: const Text('Head'),
        ),
      );
      Color? icon() =>
          IconTheme.of(tester.element(find.byIcon(Icons.star))).color;

      await tester.pumpWidget(item());
      expect(_surface(tester).color, _cs.surface);
      expect(_textColor(tester, 'Head'), _cs.onSurface);
      expect(_textColor(tester, 'Under'), _cs.onSurfaceVariant);
      expect(icon(), _cs.onSurfaceVariant);

      await tester.pumpWidget(item(selected: true));
      await tester.pumpAndSettle();
      expect(_surface(tester).color, _cs.secondaryContainer);
      expect(_textColor(tester, 'Under'), _cs.onSecondaryContainer);
      expect(icon(), _cs.onSecondaryContainer);

      // Dragged comes before selected, and disabled before both.
      await tester.pumpWidget(item(selected: true, dragged: true));
      await tester.pumpAndSettle();
      expect(_surface(tester).color, _cs.tertiaryContainer);
      expect(_surface(tester).elevation, 8);

      await tester.pumpWidget(item(selected: true, enabled: false));
      await tester.pumpAndSettle();
      expect(_surface(tester).color, _cs.surface);
      expect(icon(), _cs.onSurface.withValues(alpha: 0.38));
      expect(_surface(tester).elevation, 0);
    });
  });

  group('shape', () {
    testWidgets('morphs to 16 pressed and to 12 hovered', (tester) async {
      await tester.pumpWidget(
        _app(M3EListItem(onPressed: () {}, content: const Text('A'))),
      );
      expect(_corner(tester), 4);

      final press = await tester.startGesture(tester.getCenter(find.text('A')));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 30));
      expect(_corner(tester), inExclusiveRange(4, 16));
      await tester.pumpAndSettle();
      expect(_corner(tester), 16);
      await press.up();
      await tester.pumpAndSettle();
      expect(_corner(tester), 4);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('A')));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(_corner(tester), 12);
    });

    testWidgets('changes at once under reduced motion', (tester) async {
      Widget item(bool selected) => _app(
        M3EListItem.selectable(
          selected: selected,
          onPressed: () {},
          content: const Text('A'),
        ),
        reducedMotion: true,
      );
      await tester.pumpWidget(item(false));
      await tester.pumpWidget(item(true));
      await tester.pump();
      expect(_corner(tester), 16);
      expect(_surface(tester).color, _cs.secondaryContainer);
    });

    test('segmented: 16 on the list\'s outer corners, 4 between items', () {
      List<double> corners(int index, int count) {
        final radii = M3EListItemDefaults.segmentedShapes(
          index,
          count,
        ).shape.resolveRadii(const Rect.fromLTWH(0, 0, 400, 56));
        return [
          radii.topLeft.x,
          radii.topRight.x,
          radii.bottomRight.x,
          radii.bottomLeft.x,
        ];
      }

      expect(corners(0, 3), [16, 16, 4, 4]);
      expect(corners(1, 3), [4, 4, 4, 4]);
      expect(corners(2, 3), [4, 4, 16, 16]);
      expect(corners(0, 1), [16, 16, 16, 16]);
    });
  });

  group('behaviour', () {
    testWidgets('takes taps and long presses while enabled', (tester) async {
      final calls = <String>[];
      Widget item(bool enabled) => _app(
        M3EListItem(
          enabled: enabled,
          onPressed: () => calls.add('tap'),
          onLongPress: () => calls.add('long'),
          content: const Text('A'),
        ),
      );
      await tester.pumpWidget(item(true));
      await tester.tap(find.text('A'));
      await tester.longPress(find.text('A'));
      expect(calls, ['tap', 'long']);
      await tester.pumpWidget(item(false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A'));
      await tester.longPress(find.text('A'));
      expect(calls, ['tap', 'long']);
    });

    testWidgets('a checkable item reports the new value', (tester) async {
      final values = <bool>[];
      for (final checked in [false, true]) {
        await tester.pumpWidget(
          _app(
            M3EListItem.checkable(
              checked: checked,
              onCheckedChange: values.add,
              content: const Text('A'),
            ),
          ),
        );
        await tester.tap(find.text('A'));
      }
      expect(values, [true, false]);
    });

    testWidgets('says what it is to assistive tech', (tester) async {
      final handle = tester.ensureSemantics();
      Future<SemanticsNode> node(Widget item) async {
        await tester.pumpWidget(_app(item));
        await tester.pumpAndSettle();
        return tester.getSemantics(find.text('A'));
      }

      expect(
        await node(M3EListItem(onPressed: () {}, content: const Text('A'))),
        isSemantics(
          label: 'A',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        await node(
          M3EListItem.selectable(
            selected: true,
            onPressed: () {},
            content: const Text('A'),
          ),
        ),
        isSemantics(
          label: 'A',
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
        ),
      );
      expect(
        await node(
          M3EListItem.checkable(
            checked: true,
            enabled: false,
            onCheckedChange: (_) {},
            content: const Text('A'),
          ),
        ),
        isSemantics(
          label: 'A',
          isChecked: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });
  });
}
