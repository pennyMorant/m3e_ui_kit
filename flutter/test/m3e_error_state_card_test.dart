// The error state cards say "Retry" in the app's language by default.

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

  testWidgets('the inline card gives its button at most what the icon and the '
      'gaps leave, as a Compose Row, so a long label does not overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: _app(
          M3EInlineErrorCard(
            message: 'Failed',
            retryLabel: 'Try once more',
            onRetry: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // 320 wide, 16 padding each side, a 24dp icon and gaps of 12 and 8.
    expect(tester.getSize(find.byType(FilledButton)).width, 320 - 32 - 44);
  });
}
