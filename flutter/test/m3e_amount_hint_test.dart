// The amount decoration's default hint, as the KMP kit's
// M3EAmountFieldDefaults.placeholder() (M3EFormControls.kt) and its tests
// (M3ENumberFormatTest.kt, M3EAmountFieldLocaleUiTest.kt): a zero with two
// decimals as the app's locale writes numbers.

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:m3e_ui_kit/src/platform/m3e_number_format.dart';
import 'package:material_ui/material_ui.dart';

/// Material's English strings in any locale: the default delegate loads only
/// for English, and the hint is what these tests look at.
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

/// An amount field, with the decoration's hint saved in [hints].
Widget _field({String? hintText, List<String>? hints}) => Material(
  child: Builder(
    builder: (context) {
      final decoration = M3EInputDecoration.amount(context, hintText: hintText);
      hints?.add(decoration.hintText!);
      return TextField(decoration: decoration);
    },
  ),
);

void main() {
  group('a zero with two decimals, as the locale writes numbers', () {
    test('English and Japanese write a point', () {
      expect(zeroAmountFor(const Locale('en', 'US')), '0.00');
      expect(zeroAmountFor(const Locale('ja', 'JP')), '0.00');
    });

    test('German and French write a comma', () {
      expect(zeroAmountFor(const Locale('de', 'DE')), '0,00');
      expect(zeroAmountFor(const Locale('fr', 'FR')), '0,00');
    });

    test('the region decides: Swiss German writes a point', () {
      expect(zeroAmountFor(const Locale('de', 'CH')), '0.00');
      expect(zeroAmountFor(const Locale('de')), '0,00');
    });

    test('a locale with its own digits writes them', () {
      // Egyptian Arabic: Arabic-Indic digits and the Arabic decimal
      // separator.
      expect(
        zeroAmountFor(const Locale('ar', 'EG')),
        '\u0660\u066B\u0660\u0660',
      );
    });

    test('a script and a region: the region\'s data', () {
      expect(
        zeroAmountFor(
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'TW',
          ),
        ),
        '0.00',
      );
    });

    test('a locale intl does not know writes a point, as English', () {
      expect(zeroAmountFor(const Locale('xx', 'YY')), '0.00');
      expect(zeroAmountFor(const Locale('und')), '0.00');
    });
  });

  group('M3EInputDecoration.amount\'s hint', () {
    testWidgets('by default, in the app\'s locale: German writes a comma', (
      tester,
    ) async {
      var locale = const Locale('de', 'DE');
      late StateSetter setLocale;
      final hints = <String>[];
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            setLocale = setState;
            return MaterialApp(
              locale: locale,
              supportedLocales: const [Locale('de', 'DE'), Locale('en', 'US')],
              localizationsDelegates: const [
                _AnyLocaleMaterial(),
                _AnyLocaleCupertino(),
                DefaultWidgetsLocalizations.delegate,
              ],
              home: _field(hints: hints),
            );
          },
        ),
      );
      expect(find.text('0,00'), findsOneWidget);
      expect(find.text('0.00'), findsNothing);
      expect(hints.last, '0,00');

      setLocale(() => locale = const Locale('en', 'US'));
      await tester.pumpAndSettle();
      expect(find.text('0.00'), findsOneWidget);
      expect(find.text('0,00'), findsNothing);
    });

    testWidgets('outside a Localizations, in the platform\'s locale', (
      tester,
    ) async {
      tester.platformDispatcher.localeTestValue = const Locale('fr', 'FR');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      final hints = <String>[];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: Builder(
              builder: (context) {
                hints.add(M3EInputDecoration.defaultAmountHint(context));
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(hints, ['0,00']);
    });

    testWidgets('the app\'s own hint wins', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de', 'DE'),
          supportedLocales: const [Locale('de', 'DE')],
          localizationsDelegates: const [
            _AnyLocaleMaterial(),
            _AnyLocaleCupertino(),
            DefaultWidgetsLocalizations.delegate,
          ],
          home: _field(hintText: 'Betrag'),
        ),
      );
      expect(find.text('Betrag'), findsOneWidget);
      expect(find.text('0,00'), findsNothing);
    });
  });
}
