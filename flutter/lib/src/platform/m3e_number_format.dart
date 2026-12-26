import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Zero with two decimals, as [locale] writes numbers: "0.00" in English,
/// "0,00" in German or French, in the locale's own digits where it uses them
/// ("٠٫٠٠" in Egyptian Arabic). The KMP kit's `zeroAmountText`.
///
/// Formatted by `intl`'s [NumberFormat] with two decimals, from the data of
/// [locale]'s language and region, else its language's; a locale `intl` has
/// no data for writes it as English does, "0.00". Worked out once for each
/// locale.
String zeroAmountFor(Locale locale) => _zeroAmounts.putIfAbsent(
  locale.toString(),
  () => NumberFormat.decimalPatternDigits(
    locale: _numberLocale(locale),
    decimalDigits: 2,
  ).format(0),
);

final Map<String, String> _zeroAmounts = {};

/// The name of the `intl` number data for [locale]: its language and region
/// (`zh_TW` for zh-Hant-TW), else what [Intl.verifiedLocale] falls back to
/// (its language), else English.
String _numberLocale(Locale locale) {
  final country = locale.countryCode;
  if (country != null) {
    final regional = Intl.canonicalizedLocale(
      '${locale.languageCode}_$country',
    );
    if (NumberFormat.localeExists(regional)) return regional;
  }
  return Intl.verifiedLocale(
    locale.toString(),
    NumberFormat.localeExists,
    onFailure: (_) => 'en',
  )!;
}
