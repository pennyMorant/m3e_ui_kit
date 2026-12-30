import 'dart:math' as math;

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

  testWidgets('a plain child that replaces a hidden item is shown', (
    tester,
  ) async {
    await tester.pumpWidget(_menu(expanded: false, children: [_item('Item')]));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      _menu(expanded: false, children: const [Text('plain')]),
    );
    await tester.pumpWidget(
      _menu(expanded: true, children: const [Text('plain')]),
    );
    await tester.pumpAndSettle();

    expect(find.text('plain').hitTestable(), findsOneWidget);
  });

  testWidgets('has a dry layout and intrinsic sizes that match its layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      _menu(expanded: true, children: [_item('New entry'), _item('Scan')]),
    );
    await tester.pumpAndSettle();

    final menu = tester.renderObject<RenderBox>(find.byType(M3EFabMenu));
    final constraints = menu.constraints;
    expect(menu.getDryLayout(constraints), menu.size);
    expect(menu.getMaxIntrinsicWidth(double.infinity), menu.size.width);
    expect(menu.getMaxIntrinsicHeight(menu.size.width), menu.size.height);
    expect(tester.takeException(), isNull);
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

  testWidgets('the toggle FAB overshoots past its initial size on closing', (
    tester,
  ) async {
    var expanded = true;
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(),
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return M3EToggleFab(
                  checked: expanded,
                  onCheckedChange: (_) {},
                  containerSize: M3EToggleFabDefaults.containerSizeMedium(),
                  builder: (context, progress) => const Icon(Icons.add),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    rebuild(() => expanded = false);
    var largest = 0.0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      largest = math.max(
        largest,
        tester.getSize(find.byType(Material).last).width,
      );
    }
    // FastSpatial (damping 0.6) carries the 80dp container about 2dp past.
    expect(largest, greaterThan(81));
    expect(tester.getSize(find.byType(M3EToggleFab)).width, 80);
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

    testWidgets('an item opens from the end side (${direction.name})', (
      tester,
    ) async {
      Widget menu(bool expanded) => _menu(
        expanded: expanded,
        direction: direction,
        children: [_item('A very long label here'), _item('Scan')],
      );
      Rect item() => tester.getRect(
        find.ancestor(
          of: find.text('Scan'),
          matching: find.byType(M3EFabMenuItem),
        ),
      );
      await tester.pumpWidget(menu(true));
      await tester.pumpAndSettle();
      final full = item();
      final label = tester.getRect(find.text('Scan'));
      // Settled, the label is 24dp in from the item's end.
      expect(
        rtl ? label.left - full.left : full.right - label.right,
        closeTo(24, 0.01),
      );

      await tester.pumpWidget(menu(false));
      await tester.pumpAndSettle();
      await tester.pumpWidget(menu(true));
      var partway = 0;
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        final now = item();
        if (now.width <= 1 || now.width >= full.width - 1) continue;
        partway++;
        final text = tester.getRect(find.text('Scan'));
        // The end side stays put; the start side is cut off.
        expect(
          rtl ? now.left : now.right,
          closeTo(rtl ? full.left : full.right, 0.01),
        );
        expect(
          rtl ? text.left - now.left : now.right - text.right,
          closeTo(24, 0.01),
        );
      }
      expect(partway, greaterThan(0), reason: 'saw the item partway open');
      await tester.pumpAndSettle();
    });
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

    testWidgets('keeps one margin of 16dp, open or closed', (tester) async {
      expect(
        (await button(tester)).bottomRight,
        offsetMoreOrLessEquals(const Offset(784, 584)),
      );
      final open = await button(tester, expanded: true);
      expect(open.right, 784);
      expect(find.text('A').hitTestable(), findsOneWidget);
      expect(
        (await button(tester, direction: TextDirection.rtl)).bottomLeft,
        offsetMoreOrLessEquals(const Offset(16, 584)),
      );
    });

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
