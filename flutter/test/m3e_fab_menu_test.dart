import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _menu({
  required bool expanded,
  required List<Widget> children,
  VoidCallback? onBackgroundTap,
  TextDirection direction = TextDirection.ltr,
  double Function(double progress)? buttonSize,
}) {
  return MaterialApp(
    theme: M3ETheme.light(),
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onBackgroundTap,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: M3EFabMenu(
                expanded: expanded,
                button: M3EToggleFab(
                  checked: expanded,
                  onCheckedChange: (_) {},
                  containerSize: buttonSize,
                  builder: (context, progress) => const Icon(Icons.add),
                ),
                children: children,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

M3EFabMenuItem _item(String label) => M3EFabMenuItem(
  onPressed: () {},
  icon: const Icon(Icons.edit_outlined),
  text: Text(label),
);

void main() {
  testWidgets('taps between and beside the items reach the content below', (
    tester,
  ) async {
    var background = 0;
    await tester.pumpWidget(
      _menu(
        expanded: true,
        onBackgroundTap: () => background++,
        children: [_item('A very long label here'), _item('B')],
      ),
    );
    await tester.pumpAndSettle();

    final long = tester.getRect(
      find.ancestor(
        of: find.text('A very long label here'),
        matching: find.byType(M3EFabMenuItem),
      ),
    );
    final short = tester.getRect(
      find.ancestor(of: find.text('B'), matching: find.byType(M3EFabMenuItem)),
    );
    // Beside the short item, under the long one.
    await tester.tapAt(Offset(long.left + 4, short.center.dy));
    // In the 4dp gap between the two.
    await tester.tapAt(Offset(short.center.dx, (long.bottom + short.top) / 2));
    expect(background, 2);
  });

  testWidgets('items that overflow scroll under the button, as upstream', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 360));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _menu(
        expanded: true,
        children: [for (var i = 0; i < 6; i++) _item('Item $i')],
      ),
    );
    await tester.pumpAndSettle();

    final menu = tester.getRect(find.byType(M3EFabMenu));
    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    // The viewport spans the whole menu; the button sits over its bottom.
    expect(viewport.top, menu.top);
    expect(viewport.bottom, menu.bottom);
    final button = tester.getRect(find.byType(M3EToggleFab));
    expect(button.bottom, menu.bottom - 16);

    // Scrolled to the end, the last item ends 8dp above the button.
    await tester.drag(find.text('Item 0'), const Offset(0, -400));
    await tester.pumpAndSettle();
    final last = tester.getRect(
      find.ancestor(
        of: find.text('Item 5'),
        matching: find.byType(M3EFabMenuItem),
      ),
    );
    expect(last.bottom, closeTo(button.top - 8, 0.01));
  });

  // Compose's FloatingActionButtonMenu places the items column, each item
  // and the button with `horizontalAlignment.align(..., layoutDirection)`
  // (Alignment.End by default), and each item's content the same way as its
  // width grows; ToggleFloatingActionButton puts its container at
  // Alignment.TopEnd of its initial size. End is the right side in LTR and
  // the left side in RTL.
  for (final direction in TextDirection.values) {
    final rtl = direction == TextDirection.rtl;

    testWidgets(
      'items and the button keep to the end side (${direction.name})',
      (tester) async {
        await tester.pumpWidget(
          _menu(
            expanded: true,
            direction: direction,
            buttonSize: M3EToggleFabDefaults.containerSizeMedium(),
            children: [_item('A very long label here'), _item('B')],
          ),
        );
        await tester.pumpAndSettle();

        Rect itemRect(String label) => tester.getRect(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(M3EFabMenuItem),
          ),
        );
        double end(Rect r) => rtl ? r.left : r.right;

        final menu = tester.getRect(find.byType(M3EFabMenu));
        // The menu sits at the end of the screen, 16dp in.
        final menuEnd = rtl ? menu.left + 16 : menu.right - 16;
        final long = itemRect('A very long label here');
        final short = itemRect('B');
        expect(short.width, lessThan(long.width));
        expect(end(long), menuEnd);
        expect(end(short), menuEnd);

        final button = tester.getRect(find.byType(M3EToggleFab));
        expect(button.width, 80);
        expect(end(button), menuEnd);

        // Open, the 56dp close button sits at the top end of the 80dp one.
        final container = tester.getRect(
          find
              .descendant(
                of: find.byType(M3EToggleFab),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(container.size, const Size(56, 56));
        expect(container.top, button.top);
        expect(end(container), end(button));
      },
    );
  }

  group('M3EFabMenuLocation', () {
    Future<Rect> button(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
      bool expanded = false,
      double systemBar = 0,
      Widget? bottomBar,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: M3ETheme.light(useDynamicColor: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: EdgeInsets.only(bottom: systemBar),
              viewPadding: EdgeInsets.only(bottom: systemBar),
            ),
            child: Directionality(textDirection: direction, child: child!),
          ),
          home: Scaffold(
            bottomNavigationBar: bottomBar,
            floatingActionButtonLocation: const M3EFabMenuLocation(),
            floatingActionButton: M3EExpandableFab(
              expanded: expanded,
              onToggle: () {},
              actions: [
                M3EFabAction(label: 'A', icon: Icons.add, onTap: () {}),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(find.byType(M3EToggleFab));
    }

    testWidgets('stays above the bars at the bottom', (tester) async {
      expect((await button(tester, systemBar: 24)).bottom, 600 - 24 - 16);
      const bar = SizedBox(height: 80);
      expect(
        (await button(tester, systemBar: 24, bottomBar: bar)).bottom,
        600 - 80 - 16,
      );
    });
  });

  testWidgets('back closes the kit\'s menu before it leaves the page', (
    tester,
  ) async {
    var expanded = false;
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const Text('Home')),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Align(
              alignment: Alignment.bottomRight,
              child: M3EExpandableFab(
                expanded: expanded,
                onToggle: () => setState(() => expanded = !expanded),
                actions: [
                  M3EFabAction(label: 'New', icon: Icons.add, onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(M3EToggleFab));
    await tester.pumpAndSettle();
    expect(expanded, isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(expanded, isFalse);
    expect(find.byType(M3EExpandableFab), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });
}
