import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

const _all = {
  M3ESheetValue.hidden,
  M3ESheetValue.partiallyExpanded,
  M3ESheetValue.expanded,
};
const _content = ValueKey('content');

void main() {
  late GlobalKey<M3EBottomSheetScaffoldState> key;
  late List<M3ESheetValue> values;

  setUp(() {
    key = GlobalKey();
    values = [];
  });

  Future<void> show(
    WidgetTester tester, {
    Set<M3ESheetValue> enabled = const {
      M3ESheetValue.partiallyExpanded,
      M3ESheetValue.expanded,
    },
    M3ESheetValue initial = M3ESheetValue.partiallyExpanded,
    double height = 352,
    bool swipe = true,
    bool reducedMotion = false,
    EdgeInsets padding = EdgeInsets.zero,
    ScrollableWidgetBuilder? sheet,
    Widget body = const SizedBox.expand(),
  }) => tester.pumpWidget(
    MaterialApp(
      theme: M3ETheme.light(useDynamicColor: false),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 600),
          padding: padding,
          viewPadding: padding,
          disableAnimations: reducedMotion,
        ),
        child: M3EBottomSheetScaffold(
          key: key,
          enabledValues: enabled,
          initialValue: initial,
          swipeEnabled: swipe,
          onValueChanged: values.add,
          sheetBuilder:
              sheet ??
              (_, _) => SizedBox(
                key: _content,
                height: height,
                width: double.infinity,
              ),
          body: body,
        ),
      ),
    ),
  );

  // The handle is 48 high.
  double top(WidgetTester tester) => tester.getTopLeft(find.byKey(_content)).dy;
  final handle = find.descendant(
    of: find.byType(M3EBottomSheetScaffold),
    matching: find.byType(InkWell),
  );

  testWidgets('peeks out, and a tap on the handle moves it', (tester) async {
    await show(tester);
    expect(top(tester), 600 - 56 + 48);
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    await tester.tap(handle);
    await tester.pump();
    expect(key.currentState!.targetValue, M3ESheetValue.expanded);
    await tester.pumpAndSettle();
    expect(top(tester), 600 - 352);
    await tester.tap(handle);
    await tester.pumpAndSettle();
    expect(top(tester), 600 - 56 + 48);
    expect(values, [M3ESheetValue.expanded, M3ESheetValue.partiallyExpanded]);
  });

  testWidgets('drags, and settles where it is nearest', (tester) async {
    await show(tester);
    // It has 344 to go.
    await tester.timedDrag(
      handle,
      const Offset(0, -120),
      const Duration(seconds: 3),
    );
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveBy(const Offset(0, -20));
    await gesture.moveBy(const Offset(0, -230));
    await tester.pump();
    expect(top(tester), lessThan(600 - 56 + 48 - 200));
    expect(key.currentState!.targetValue, M3ESheetValue.expanded);
    // Not past its height.
    await gesture.moveBy(const Offset(0, -290));
    await tester.pump(const Duration(seconds: 1));
    expect(top(tester), 600 - 352);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(values, [M3ESheetValue.expanded]);
  });

  testWidgets('without swiping, the handle still works', (tester) async {
    await show(tester, swipe: false);
    await tester.drag(handle, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    await tester.tap(handle);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.expanded);
  });

  group('with a list', () {
    Widget list(BuildContext _, ScrollController controller) => ListView(
      key: _content,
      controller: controller,
      physics: const ClampingScrollPhysics(),
      children: [
        for (var i = 0; i < 60; i++) SizedBox(height: 50, child: Text('$i')),
      ],
    );
    ScrollPosition position(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable).last).position;

    testWidgets('dragging it up expands the sheet, then scrolls', (
      tester,
    ) async {
      await show(tester, sheet: list, padding: const EdgeInsets.only(top: 24));
      key.currentState!.expand();
      await tester.pumpAndSettle();
      // Below the status bar.
      expect(top(tester), 24 + 48);
      key.currentState!.partialExpand();
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(const Offset(400, 596));
      await gesture.moveBy(const Offset(0, -20));
      await gesture.moveBy(const Offset(0, -300));
      expect(position(tester).pixels, 0);
      await gesture.moveBy(const Offset(0, -250));
      await tester.pump(const Duration(seconds: 1));
      expect(top(tester), 24 + 48);
      expect(position(tester).pixels, greaterThan(20));
      // Back down: the list first, and then the sheet.
      final scrolled = position(tester).pixels;
      await gesture.moveBy(Offset(0, scrolled));
      await tester.pump();
      expect(position(tester).pixels, 0);
      expect(top(tester), 24 + 48);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump(const Duration(seconds: 1));
      expect(top(tester), 24 + 48 + 100);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(top(tester), 24 + 48);
    });
  });

  testWidgets('a screen reader can move it', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, enabled: _all);
    SemanticsNode node() =>
        tester.getSemantics(find.bySemanticsLabel('Drag handle'));
    bool has(SemanticsAction action) =>
        node().getSemanticsData().hasAction(action);
    expect(has(SemanticsAction.expand), isTrue);
    expect(has(SemanticsAction.collapse), isFalse);
    expect(has(SemanticsAction.dismiss), isTrue);
    node().owner!.performAction(node().id, SemanticsAction.expand);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.expanded);
    expect(has(SemanticsAction.expand), isFalse);
    node().owner!.performAction(node().id, SemanticsAction.collapse);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    semantics.dispose();
  });

  testWidgets('an app that rebuilds on a value may stop the swipe in a drag', (
    tester,
  ) async {
    var swipe = true;
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        theme: M3ETheme.light(useDynamicColor: false),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(800, 600),
            disableAnimations: true,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return M3EBottomSheetScaffold(
                key: key,
                swipeEnabled: swipe,
                onValueChanged: (value) => setState(() => values.add(value)),
                sheetBuilder: (_, _) =>
                    const SizedBox(height: 352, width: double.infinity),
                body: const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    );
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveBy(const Offset(0, -30));
    await gesture.moveBy(const Offset(0, -270));
    await tester.pump();
    rebuild(() => swipe = false);
    await tester.pumpAndSettle();
    await gesture.up();
    expect(tester.takeException(), isNull);
    expect(key.currentState!.value, M3ESheetValue.expanded);
    expect(values, [M3ESheetValue.expanded]);
  });
}
