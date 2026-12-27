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

  group('their buttons keep Compose\'s ButtonDefaults.ContentPadding at 200% '
      'text, where Flutter\'s narrow theirs', () {
    for (final (name, card) in <(String, Widget)>[
      (
        'M3EErrorStateCard',
        M3EErrorStateCard(message: 'Failed', onRetry: () {}),
      ),
      (
        'M3EInlineErrorCard',
        M3EInlineErrorCard(message: 'Failed', onRetry: () {}),
      ),
      (
        'M3EEmptyStateCard',
        M3EEmptyStateCard(
          title: 'Empty',
          subtitle: 'Nothing here',
          actionLabel: 'Retry',
          onAction: () {},
        ),
      ),
    ]) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _app(card),
          ),
        );
        final button = tester.getRect(find.byType(FilledButton));
        final label = tester.getRect(find.text('Retry'));
        expect(button.width, label.width + 48);
        expect(button.height, label.height + 16);
      });
    }
  });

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

  testWidgets('retryIcon is 18dp, 8dp before the label', (tester) async {
    await tester.pumpWidget(
      _app(
        M3EErrorStateCard(
          message: 'Failed',
          onRetry: () {},
          retryIcon: Icons.refresh_rounded,
        ),
      ),
    );
    final icon = tester.getRect(find.byIcon(Icons.refresh_rounded));
    expect(icon.size, const Size.square(18));
    expect(tester.getRect(find.text('Retry')).left - icon.right, 8);
    // ButtonWithIconContentPadding: 16 before the icon.
    expect(
      icon.left -
          tester
              .getRect(
                find.descendant(
                  of: find.byType(FilledButton),
                  matching: find.byType(Material),
                ),
              )
              .left,
      16,
    );
  });
}
