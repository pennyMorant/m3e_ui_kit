// M3EListItem and M3ESegmentedListItem, as Compose's ListItem and
// SegmentedListItem (ListItem.kt, ListItemDefaults.kt).

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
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
