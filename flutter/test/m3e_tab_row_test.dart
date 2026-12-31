// M3ETabRow, as Compose's PrimaryTabRow, SecondaryTabRow and their
// scrollable forms (TabRow.kt, Tab.kt).

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

final ThemeData _theme = M3ETheme.light(useDynamicColor: false);
List<M3ETab> _tabs(List<String> labels) => [
  for (final label in labels) M3ETab(text: Text(label)),
];

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    int length = 3,
    int initialIndex = 0,
    bool reducedMotion = false,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: _theme,
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          disableAnimations: reducedMotion,
        ),
        child: Directionality(
          textDirection: direction,
          child: DefaultTabController(
            length: length,
            initialIndex: initialIndex,
            child: Align(alignment: Alignment.topLeft, child: child),
          ),
        ),
      ),
    ),
  );

  RenderObject row(WidgetTester tester) => tester.renderObject(
    find.byWidgetPredicate((w) => '${w.runtimeType}' == '_TabRowLayout'),
  );

  testWidgets('a press selects, and the indicator springs past and back', (
    tester,
  ) async {
    final taps = <int>[];
    await show(
      tester,
      M3ETabRow.secondary(tabs: _tabs(['A', 'B']), onTap: taps.add),
      length: 2,
    );
    await tester.pump();
    await tester.tap(find.text('B'));
    await tester.pump();
    var furthest = 0.0;
    final paint = _RectProbe((rect) {
      if (rect.left > furthest) furthest = rect.left;
    });
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 8));
      paint.visit(row(tester));
    }
    expect(taps, [1]);
    // defaultSpatial overshoots.
    expect(furthest, greaterThan(401));
    await tester.pumpAndSettle();
    expect(
      row(tester),
      paints..rect(rect: const Rect.fromLTRB(400, 45, 800, 48)),
    );
  });

  testWidgets('follows a TabBarView, from halfway through the swipe', (
    tester,
  ) async {
    await show(
      tester,
      Column(
        children: [
          M3ETabRow(tabs: _tabs(['A', 'B', 'C'])),
          const Expanded(
            child: TabBarView(children: [Text('1'), Text('2'), Text('3')]),
          ),
        ],
      ),
    );
    bool selected(String label) => tester
        .getSemantics(find.text(label))
        .flagsCollection
        .isSelected
        .toBoolOrNull()!;
    final handle = tester.ensureSemantics();
    final gesture = await tester.startGesture(const Offset(700, 300));
    await gesture.moveBy(const Offset(-300, 0));
    await tester.pump();
    expect(selected('A'), isTrue);
    await gesture.moveBy(const Offset(-200, 0));
    await tester.pump();
    expect(selected('B'), isTrue);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(selected('B'), isTrue);
    handle.dispose();
  });

  testWidgets('a scrollable row brings the selected tab to the middle', (
    tester,
  ) async {
    final labels = [for (var i = 0; i < 20; i++) 'Tab $i'];
    await show(
      tester,
      M3ETabRow.scrollable(tabs: _tabs(labels)),
      length: 20,
      initialIndex: 10,
    );
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Tab 10')).dx,
      moreOrLessEquals(400, epsilon: 0.5),
    );
    await tester.tap(find.text('Tab 12'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('Tab 12')).dx,
      moreOrLessEquals(400, epsilon: 0.5),
    );
  });

  testWidgets('right to left, the first tab is on the right', (tester) async {
    await show(
      tester,
      M3ETabRow.secondary(tabs: _tabs(['A', 'B'])),
      length: 2,
      direction: TextDirection.rtl,
    );
    expect(tester.getCenter(find.text('A')).dx, moreOrLessEquals(600));
    expect(
      row(tester),
      paints..rect(rect: const Rect.fromLTRB(400, 45, 800, 48)),
    );
  });

  testWidgets('a disabled tab takes no press', (tester) async {
    final taps = <int>[];
    await show(
      tester,
      M3ETabRow(
        tabs: const [
          M3ETab(text: Text('A')),
          M3ETab(text: Text('B'), enabled: false),
        ],
        onTap: taps.add,
      ),
      length: 2,
    );
    await tester.tap(find.text('B'));
    expect(taps, isEmpty);
  });

  testWidgets('is read as tabs of a tab bar', (tester) async {
    final handle = tester.ensureSemantics();
    await show(tester, M3ETabRow(tabs: _tabs(['A', 'B', 'C'])));
    final node = tester.getSemantics(find.text('B'));
    expect(node.role, SemanticsRole.tab);
    expect(node.label, contains('B'));
    expect(node.label, contains('Tab 2 of 3'));
    handle.dispose();
  });

  testWidgets('takes another controller', (tester) async {
    final first = TabController(length: 2, vsync: tester);
    final second = TabController(length: 2, vsync: tester, initialIndex: 1);
    await show(
      tester,
      M3ETabRow.secondary(tabs: _tabs(['A', 'B']), controller: first),
    );
    await tester.pump();
    await show(
      tester,
      M3ETabRow.secondary(tabs: _tabs(['A', 'B']), controller: second),
    );
    first.dispose();
    await tester.pumpAndSettle();
    expect(
      row(tester),
      paints..rect(rect: const Rect.fromLTRB(400, 45, 800, 48)),
    );
    await tester.pumpWidget(const SizedBox());
    second.dispose();
  });
}

/// Reads the last rectangle a render object draws.
class _RectProbe {
  _RectProbe(this.onRect);

  final void Function(Rect rect) onRect;

  void visit(RenderObject object) {
    expect(
      object,
      paints..something((method, arguments) {
        if (method != #drawRect) return false;
        onRect(arguments[0] as Rect);
        return true;
      }),
    );
  }
}
