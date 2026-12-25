// Renders each example of doc_snippets_split_button.dart and works it once,
// so the guide shows code that compiles and does what the text says.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'doc_snippets_split_button.dart' as snippets;

Widget _app(Widget body) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  home: Scaffold(body: Center(child: body)),
);

void main() {
  testWidgets('split button', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      _app(
        snippets.SplitButtonDemo(
          onSend: () => calls.add('send'),
          onSchedule: () => calls.add('schedule'),
          onSaveDraft: () => calls.add('draft'),
        ),
      ),
    );
    await tester.tap(find.text('Send'));
    expect(calls, ['send']);

    // The trailing button opens the menu and is checked while it is open.
    await tester.tap(find.byType(M3ESplitButtonTrailingButton));
    await tester.pumpAndSettle();
    expect(find.text('Schedule send'), findsOneWidget);
    expect(
      tester
          .widget<M3ESplitButtonTrailingButton>(
            find.byType(M3ESplitButtonTrailingButton),
          )
          .value,
      isTrue,
    );
    await tester.tap(find.text('Schedule send'));
    await tester.pumpAndSettle();
    expect(calls, ['send', 'schedule']);
    expect(find.text('Save draft'), findsNothing);
    expect(
      tester
          .widget<M3ESplitButtonTrailingButton>(
            find.byType(M3ESplitButtonTrailingButton),
          )
          .value,
      isFalse,
    );

    // Pressed again while open, it closes the menu.
    await tester.tap(find.byType(M3ESplitButtonTrailingButton));
    await tester.pumpAndSettle();
    expect(find.text('Save draft'), findsOneWidget);
    await tester.tap(find.byType(M3ESplitButtonTrailingButton));
    await tester.pumpAndSettle();
    expect(find.text('Save draft'), findsNothing);
  });

  testWidgets('split button sizes', (tester) async {
    var shared = 0;
    await tester.pumpWidget(
      _app(snippets.SplitButtonSizesDemo(onShare: () => shared++)),
    );
    expect(tester.getSize(find.byType(M3ESplitButtonLeadingButton)).height, 56);
    expect(
      tester.getSize(find.byType(M3ESplitButtonTrailingButton)),
      const Size(56, 56),
    );
    await tester.tap(find.text('Share'));
    expect(shared, 1);
    await tester.tap(find.byType(M3ESplitButtonTrailingButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<M3ESplitButtonTrailingButton>(
            find.byType(M3ESplitButtonTrailingButton),
          )
          .value,
      isTrue,
    );
  });
}
