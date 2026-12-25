// Renders each example of doc_snippets_button_group.dart and works it once,
// so the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_button_group.dart' as snippets;

Widget _app(Widget body) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(
    body: Center(
      child: Padding(padding: const EdgeInsets.all(16), child: body),
    ),
  ),
);

void main() {
  setUp(M3EHaptics.resetThrottle);

  testWidgets('toggle button', (tester) async {
    await tester.pumpWidget(_app(const snippets.ToggleButtonDemo()));
    expect(find.byIcon(Icons.star_border_rounded), findsOneWidget);
    await tester.tap(find.text('Starred'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
    expect(
      tester.widget<M3EToggleButton>(find.byType(M3EToggleButton)).value,
      isTrue,
    );
  });

  testWidgets('button group', (tester) async {
    final done = <String>[];
    await tester.pumpWidget(
      _app(
        snippets.editActions(
          copy: () => done.add('copy'),
          paste: () => done.add('paste'),
          share: () => done.add('share'),
        ),
      ),
    );
    expect(find.byType(M3EButtonGroup), findsOneWidget);
    await tester.tap(find.text('Paste'));
    await tester.tap(find.text('Share'));
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(done, ['paste', 'share', 'copy']);
    expect(find.byIcon(Icons.more_vert), findsOneWidget);
    expect(find.byIcon(Icons.more_vert).hitTestable(), findsNothing);
  });

  testWidgets('button group on a narrow screen', (tester) async {
    final done = <String>[];
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 260,
          child: snippets.editActions(
            copy: () => done.add('copy'),
            paste: () => done.add('paste'),
            share: () => done.add('share'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Share'));
    await tester.pumpAndSettle();
    expect(done, ['share']);
  });

  testWidgets('connected button group', (tester) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(width: 328, child: snippets.ConnectedButtonGroupDemo()),
      ),
    );
    bool checked(String label) => tester
        .widget<M3EToggleButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(M3EToggleButton),
          ),
        )
        .value;
    expect(checked('Day'), isTrue);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(checked('Day'), isFalse);
    expect(checked('Month'), isTrue);
    expect(find.byType(M3EToggleButton), findsNWidgets(3));
  });
}
