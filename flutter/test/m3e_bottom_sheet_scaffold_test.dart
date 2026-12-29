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

  testWidgets('is centred, and no wider than 640', (tester) async {
    await show(tester);
    final rect = tester.getRect(find.byKey(_content));
    expect((rect.left, rect.right), (80, 720));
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

  testWidgets('a fling goes to the next stop', (tester) async {
    await show(tester, enabled: _all);
    await tester.fling(handle, const Offset(0, -60), 800);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.expanded);
    await tester.fling(handle, const Offset(0, 60), 800);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    await tester.fling(handle, const Offset(0, 80), 800);
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.hidden);
    expect(key.currentState!.isVisible, isFalse);
  });

  testWidgets('hides, and shows again', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, enabled: _all, initial: M3ESheetValue.hidden);
    expect(top(tester), 648);
    expect(find.semantics.byLabel('Drag handle'), findsNothing);
    key.currentState!.show();
    await tester.pumpAndSettle();
    expect(key.currentState!.value, M3ESheetValue.partiallyExpanded);
    expect(find.semantics.byLabel('Drag handle'), findsOne);
    key.currentState!.hide();
    await tester.pumpAndSettle();
    expect(top(tester), 648);
    semantics.dispose();
  });

  testWidgets('springs past its height without a gap', (tester) async {
    await show(tester);
    key.currentState!.expand();
    var highest = 600.0;
    await tester.pump();
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final sheet = tester.getRect(
        find
            .ancestor(of: find.byKey(_content), matching: find.byType(Material))
            .first,
      );
      expect(sheet.bottom, greaterThanOrEqualTo(600 - 0.01));
      expect(
        tester.getRect(find.byKey(_content)).height,
        moreOrLessEquals(352),
      );
      if (sheet.top < highest) highest = sheet.top;
    }
    expect(highest, lessThan(200));
    await tester.pumpAndSettle();
    expect(top(tester), 248);
  });

  testWidgets('follows its content', (tester) async {
    await show(tester);
    key.currentState!.expand();
    await tester.pumpAndSettle();
    await show(tester, height: 252);
    expect(top(tester), 600 - 252);
    // On its way, it goes on to where the end is now.
    key.currentState!.partialExpand();
    await tester.pumpAndSettle();
    key.currentState!.expand();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await show(tester, height: 302);
    await tester.pumpAndSettle();
    expect(top(tester), 600 - 302);
    expect(key.currentState!.value, M3ESheetValue.expanded);
  });

  testWidgets('no taller than its peek, it has nowhere to go', (tester) async {
    await show(tester, height: 4);
    await tester.pump();
    expect(key.currentState!.value, M3ESheetValue.expanded);
    expect(top(tester), 600 - 56 + 48);
    await tester.tap(handle);
    await tester.drag(handle, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(top(tester), 600 - 56 + 48);
    expect(values, isEmpty);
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

  testWidgets('losing the swipe in a drag, it settles', (tester) async {
    await show(tester);
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await gesture.moveBy(const Offset(0, -20));
    await gesture.moveBy(const Offset(0, -80));
    await show(tester, swipe: false);
    await tester.pumpAndSettle();
    expect(top(tester), 600 - 56 + 48);
    await gesture.up();
  });

  testWidgets('moves at once under reduced motion', (tester) async {
    await show(tester, reducedMotion: true);
    key.currentState!.expand();
    await tester.pump();
    await tester.pump();
    expect(top(tester), 600 - 352);
    expect(values, [M3ESheetValue.expanded]);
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

    testWidgets('a fling up expands the sheet alone', (tester) async {
      await show(tester, sheet: list);
      await tester.flingFrom(
        const Offset(400, 596),
        const Offset(0, -100),
        1500,
      );
      await tester.pumpAndSettle();
      expect(key.currentState!.value, M3ESheetValue.expanded);
      expect(position(tester).pixels, 0);
    });

    testWidgets('flung to its top, it leaves the sheet up', (tester) async {
      await show(tester, sheet: list, initial: M3ESheetValue.expanded);
      position(tester).jumpTo(200);
      await tester.pump();
      await tester.fling(find.byType(ListView), const Offset(0, 50), 3000);
      await tester.pumpAndSettle();
      expect(position(tester).pixels, 0);
      expect(key.currentState!.value, M3ESheetValue.expanded);
    });
  });

  testWidgets('the page keeps clear of the peeking sheet', (tester) async {
    late EdgeInsets padding;
    await show(
      tester,
      padding: const EdgeInsets.only(bottom: 24),
      body: Builder(
        builder: (context) {
          padding = MediaQuery.paddingOf(context);
          return const SizedBox.expand();
        },
      ),
    );
    expect(padding.bottom, 56);
  });

  testWidgets('snack bars sit above the peeking sheet', (tester) async {
    late BuildContext inside;
    await show(
      tester,
      body: Builder(
        builder: (context) {
          inside = context;
          return const SizedBox.expand();
        },
      ),
    );
    expect(M3EBottomSheetScaffold.of(inside), key.currentState);
    showM3ESnackBar(inside, message: 'Saved');
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Saved')).bottom, lessThan(600 - 56 - 16));
    key.currentState!.expand();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getRect(find.text('Saved')).bottom, greaterThan(600 - 56));
    await tester.pumpAndSettle(const Duration(seconds: 5));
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
