import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

/// Android's back closes an overflow menu first, then the page, as it does
/// Compose's `DropdownMenu`.
void main() {
  Future<void> check(WidgetTester tester, Widget bar) async {
    await tester.pumpWidget(
      MaterialApp(theme: M3ETheme.light(), home: const Scaffold()),
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => Scaffold(body: bar)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Last').hitTestable(), findsOneWidget);
      expect(
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.text('Last'),
                    matching: find.byType(MenuItemButton),
                  )
                  .first,
            )
            .width,
        greaterThanOrEqualTo(112),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Last').hitTestable(), findsNothing);
      expect(find.byWidget(bar), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byWidget(bar), findsNothing);
  }

  testWidgets('back closes the menu of a button group', (tester) async {
    await check(
      tester,
      SizedBox(
        width: 240,
        child: M3EButtonGroup(
          items: [
            for (final label in const ['First', 'Second', 'Third', 'Last'])
              M3EButtonGroupItem.clickable(onPressed: () {}, label: label),
          ],
        ),
      ),
    );
  });

  testWidgets('back closes the menu of an app bar row', (tester) async {
    await check(
      tester,
      M3EAppBarRow(
        maxItemCount: 2,
        items: [
          for (final label in const ['First', 'Second', 'Last'])
            M3EAppBarItem.clickable(
              onPressed: () {},
              icon: const Icon(Icons.star),
              label: label,
            ),
        ],
      ),
    );
  });
}
