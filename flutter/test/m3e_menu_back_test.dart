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

  // The menu then closes while the tree is being built, or taken down.
  for (final (name, bar) in [
    (
      'a button group',
      (bool narrow) => SizedBox(
        width: narrow ? 240 : 700,
        child: M3EButtonGroup(
          items: [
            for (final label in const ['First', 'Second', 'Third', 'Last'])
              M3EButtonGroupItem.clickable(onPressed: () {}, label: label),
          ],
        ),
      ),
    ),
    (
      'an app bar row',
      (bool narrow) => M3EAppBarRow(
        maxItemCount: narrow ? 2 : 3,
        items: [
          for (final label in const ['First', 'Second', 'Last'])
            M3EAppBarItem.clickable(
              onPressed: () {},
              icon: const Icon(Icons.star),
              label: label,
            ),
        ],
      ),
    ),
  ]) {
    Future<NavigatorState> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(theme: M3ETheme.light(), home: const Text('Home')),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: bar(MediaQuery.widthOf(context) < 600),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Last').hitTestable(), findsOneWidget);
      return navigator;
    }

    testWidgets('the open menu of $name goes as the window turns, and back '
        'then leaves the page', (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(800, 400);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byTooltip('More options').hitTestable(), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name leaves with its page while its menu is open', (
      tester,
    ) async {
      final navigator = await open(tester);
      navigator.pushAndRemoveUntil(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => const Text('Next'),
        ),
        (_) => false,
      );
      await tester.pumpAndSettle();
      expect(find.text('Next'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });
  }
}
