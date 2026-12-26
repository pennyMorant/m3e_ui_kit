// The error state cards against the KMP kit's: as wide as they may be, with
// no margin of their own, and "Retry" in the app's language by default.

import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  theme: M3ETheme.light(useDynamicColor: false),
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('zh'), Locale('zh', 'TW')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: Scaffold(
    body: Column(children: [SizedBox(width: 320, child: child)]),
  ),
);

void main() {
  testWidgets('the error state card fills the width, at the top, as the KMP '
      'card: no centring and no margin of its own', (tester) async {
    await tester.pumpWidget(
      _app(M3EErrorStateCard(message: 'Failed', onRetry: () {})),
    );
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(M3EErrorStateCard),
            matching: find.byType(Material),
          )
          .first,
    );
    final slot = tester.getRect(find.byType(M3EErrorStateCard));
    expect(card, slot);
    expect(card.width, 320);
    expect(card.top, 0);
  });

  for (final (locale, label) in [
    (const Locale('en'), 'Retry'),
    (const Locale('zh'), '重试'),
    (const Locale('zh', 'TW'), '重試'),
  ]) {
    testWidgets('both cards say $label by default ($locale)', (tester) async {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              M3EErrorStateCard(message: 'Failed', onRetry: () {}),
              M3EInlineErrorCard(message: 'Failed', onRetry: () {}),
            ],
          ),
          locale: locale,
        ),
      );
      expect(find.text(label), findsNWidgets(2));
    });
  }

  testWidgets('a retry label given is shown', (tester) async {
    await tester.pumpWidget(
      _app(
        M3EInlineErrorCard(
          message: 'Failed',
          retryLabel: 'Try again',
          onRetry: () {},
        ),
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
  });
}
