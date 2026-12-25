import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _menu({
  required bool expanded,
  required List<Widget> children,
  VoidCallback? onBackgroundTap,
}) {
  return MaterialApp(
    theme: M3ETheme.light(),
    home: Scaffold(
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
                builder: (context, progress) => const Icon(Icons.add),
              ),
              children: children,
            ),
          ),
        ],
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
}
