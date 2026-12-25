// Renders each example of doc_snippets_toolbar.dart and works it once, so
// the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_toolbar.dart' as snippets;

Widget _app(Widget body) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(body: body),
);

void main() {
  testWidgets('floating toolbar', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        snippets.FloatingToolbarDemo(
          onUndo: () => calls.add('undo'),
          onFormat: () => calls.add('bold'),
          onShare: () => calls.add('share'),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Undo'));
    await tester.tap(find.byTooltip('Bold'));
    await tester.tap(find.byTooltip('Share'));
    expect(calls, ['undo', 'bold', 'share']);

    // Pulling the list up hides the toolbar below the screen's edge.
    final shown = tester.getRect(find.byTooltip('Bold'));
    final screen = tester.getSize(find.byType(Scaffold));
    await tester.drag(find.text('Paragraph 2'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byTooltip('Bold')).top,
      greaterThan(screen.height),
    );

    // Pulling it down brings the toolbar back.
    await tester.drag(find.byType(ListView), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byTooltip('Bold')), shown);
  });

  testWidgets('floating toolbar with a button', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        snippets.FloatingToolbarFabDemo(
          onCompose: () => calls.add('compose'),
          onArchive: () => calls.add('archive'),
        ),
      ),
    );
    final fab = find.byType(M3EFloatingToolbarFab);
    expect(tester.getSize(fab), const Size(56, 56));
    await tester.tap(find.byTooltip('Archive'));
    await tester.tap(fab);
    expect(calls, ['archive', 'compose']);

    // Scrolling down collapses the toolbar into its larger button.
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.getSize(fab), const Size(80, 80));

    // Scrolling back up expands it.
    await tester.drag(find.byType(ListView), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(tester.getSize(fab), const Size(56, 56));
  });

  testWidgets('vertical drag handle', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const snippets.DragHandleDemo()));
    final pane = find.ancestor(
      of: find.text('Inbox'),
      matching: find.byType(SizedBox),
    );
    expect(tester.getSize(pane).width, 400);

    // Dragging the handle moves the split with it.
    await tester.drag(
      find.byType(M3EVerticalDragHandle),
      const Offset(kDragSlopDefault + 80, 0),
    );
    await tester.pump();
    expect(tester.getSize(pane).width, 480);

    // A screen reader moves it by steps.
    tester.semantics.tap(find.semantics.byLabel('Resize panes'));
    await tester.pump();
    expect(tester.getSize(pane).width, closeTo(800 * 0.75, 0.01));
    handle.dispose();
  });
}
