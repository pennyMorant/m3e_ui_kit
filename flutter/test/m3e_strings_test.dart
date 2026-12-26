import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/platform/m3e_strings.dart';
import 'package:material_ui/material_ui.dart';

/// Material's English strings in any locale: the default delegate loads only
/// for English, and the kit's labels are what these tests look at.
class _AnyLocaleMaterial extends LocalizationsDelegate<MaterialLocalizations> {
  const _AnyLocaleMaterial();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_AnyLocaleMaterial old) => false;
}

class _AnyLocaleCupertino
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _AnyLocaleCupertino();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultCupertinoLocalizations());

  @override
  bool shouldReload(_AnyLocaleCupertino old) => false;
}

void main() {
  String closeActions(Locale locale) =>
      M3EString.closeActions.forLocale(locale);

  group('the kit\'s default labels, as the KMP kit\'s', () {
    test('English, and every other language, get English', () {
      expect(closeActions(const Locale('en', 'US')), 'Close actions');
      expect(closeActions(const Locale('fr', 'FR')), 'Close actions');
      expect(closeActions(const Locale('ja', 'JP')), 'Close actions');
    });

    test('Chinese is simplified unless the locale says traditional', () {
      expect(closeActions(const Locale('zh')), '关闭操作');
      expect(closeActions(const Locale('zh', 'CN')), '关闭操作');
      expect(closeActions(const Locale('zh', 'SG')), '关闭操作');
      expect(
        closeActions(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        ),
        '关闭操作',
      );
    });

    test('the script decides before the region', () {
      expect(
        closeActions(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        '關閉操作',
      );
      expect(
        closeActions(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'CN',
          ),
        ),
        '關閉操作',
      );
      expect(
        closeActions(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'HK',
          ),
        ),
        '关闭操作',
      );
      for (final region in ['TW', 'MO']) {
        expect(
          closeActions(
            Locale.fromSubtags(
              languageCode: 'zh',
              scriptCode: 'Hans',
              countryCode: region,
            ),
          ),
          '关闭操作',
          reason: 'zh-Hans-$region',
        );
      }
    });

    test('a script counts only when the locale names it', () {
      // Flutter's Locale infers none from the region (zh-TW's likely script
      // is Hant): scriptCode is null unless the locale was given one, as the
      // platforms pass it (Android's java.util.Locale, iOS's NSLocale, both
      // only the script the tag names). The region decides.
      for (final region in ['CN', 'SG', 'TW', 'HK', 'MO']) {
        expect(Locale('zh', region).scriptCode, isNull, reason: region);
      }
      expect(const Locale('zh').scriptCode, isNull);
    });

    test('without a script, Taiwan, Hong Kong and Macau get traditional', () {
      expect(closeActions(const Locale('zh', 'TW')), '關閉操作');
      expect(closeActions(const Locale('zh', 'HK')), '關閉操作');
      expect(closeActions(const Locale('zh', 'MO')), '關閉操作');
    });

    // The app's language is the locale Flutter resolved from the device's
    // and the app's supportedLocales, as for Material's own labels: an app
    // that lists only zh is simplified Chinese, in Taiwan too.
    const all = [Locale('en'), Locale('zh'), Locale('zh', 'TW')];
    for (final (locale, supported, open, close) in [
      (const Locale('en'), all, 'Quick actions', 'Close actions'),
      (const Locale('zh', 'CN'), all, '快捷操作', '关闭操作'),
      (const Locale('zh', 'TW'), all, '快捷操作', '關閉操作'),
      (
        const Locale('zh', 'TW'),
        const [Locale('en'), Locale('zh')],
        '快捷操作',
        '关闭操作',
      ),
    ]) {
      testWidgets('the FAB menu\'s button in the app\'s language: $locale, '
          'supported ${supported.join(', ')}', (tester) async {
        final handle = tester.ensureSemantics();
        Widget app(bool expanded) => MaterialApp(
          locale: locale,
          supportedLocales: supported,
          localizationsDelegates: const [
            _AnyLocaleMaterial(),
            _AnyLocaleCupertino(),
          ],
          theme: M3ETheme.light(useDynamicColor: false),
          home: Scaffold(
            body: Align(
              alignment: AlignmentDirectional.bottomEnd,
              child: M3EExpandableFab(
                expanded: expanded,
                onToggle: () {},
                actions: const [],
              ),
            ),
          ),
        );
        await tester.pumpWidget(app(false));
        expect(find.bySemanticsLabel(open), findsOneWidget);
        await tester.pumpWidget(app(true));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(close), findsOneWidget);
        handle.dispose();
      });
    }
  });
}
