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
