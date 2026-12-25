import 'package:flutter/widgets.dart';

/// The few labels the kit supplies itself, as defaults its widgets' callers
/// can replace: in English, and in Chinese, simplified or traditional.
///
/// In any other language the English one is used; an app translated further
/// passes its own. The KMP kit has the same table (`M3EString`), which
/// `tools/check_kits.py` keeps equal to this one.
enum M3EString {
  /// A back button's name.
  back('Back', '返回', '返回'),

  /// A clear button's name.
  clear('Clear', '清除', '清除'),

  /// The name of a closed FAB menu's button.
  quickActions('Quick actions', '快捷操作', '快捷操作'),

  /// The name of an open FAB menu's button.
  closeActions('Close actions', '关闭操作', '關閉操作'),

  /// A search field's hint.
  search('Search...', '搜索', '搜尋'),

  /// A retry button's text.
  retry('Retry', '重试', '重試'),

  /// A cancel button's text.
  cancel('Cancel', '取消', '取消');

  const M3EString(
    this._english,
    this._simplifiedChinese,
    this._traditionalChinese,
  );

  final String _english;
  final String _simplifiedChinese;
  final String _traditionalChinese;

  static const Set<String> _traditionalChineseRegions = {'TW', 'HK', 'MO'};

  /// The label in [locale]'s language.
  ///
  /// Chinese is traditional when the locale says so (zh-Hant), or names no
  /// script and a region that writes it (Taiwan, Hong Kong, Macau);
  /// otherwise simplified.
  String forLocale(Locale locale) {
    if (locale.languageCode != 'zh') return _english;
    final script = locale.scriptCode;
    if (script == 'Hant') return _traditionalChinese;
    if (script == null &&
        _traditionalChineseRegions.contains(locale.countryCode)) {
      return _traditionalChinese;
    }
    return _simplifiedChinese;
  }

  /// The label in the app's language, as Material's own labels: the locale
  /// `Localizations` resolved, or the device's outside a `WidgetsApp`.
  String of(BuildContext context) => forLocale(
    Localizations.maybeLocaleOf(context) ??
        WidgetsBinding.instance.platformDispatcher.locale,
  );
}
