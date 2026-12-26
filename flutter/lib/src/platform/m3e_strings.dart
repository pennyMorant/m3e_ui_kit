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
  cancel('Cancel', '取消', '取消'),

  /// What a field in error says, as Compose UI's `default_error_message`.
  invalidInput('Invalid input', '输入无效', '輸入內容無效'),

  /// What a wait says, as Compose UI's `in_progress`.
  inProgress('In progress', '进行中', '處理中'),

  /// Material's snack bar pane title, as Compose's
  /// `m3c_snackbar_pane_title`; the KMP kit's snack bar is a pane of this
  /// name, as Compose's `SnackbarHost` makes one.
  snackBarPaneTitle('Alert', '提醒', '快訊');

  const M3EString(
    this._english,
    this._simplifiedChinese,
    this._traditionalChinese,
  );

  final String _english;
  final String _simplifiedChinese;
  final String _traditionalChinese;

  /// The label in [locale]'s language: see [labelForLocale].
  String forLocale(Locale locale) =>
      labelForLocale(locale, _english, _simplifiedChinese, _traditionalChinese);

  /// The label in the app's language: see [appLocaleOf].
  String of(BuildContext context) => forLocale(appLocaleOf(context));
}

const Set<String> _traditionalChineseRegions = {'TW', 'HK', 'MO'};

/// Of a label's three versions, the one for [locale]: [simplifiedChinese] or
/// [traditionalChinese] in Chinese, [english] in any other language.
///
/// Chinese is traditional when the locale says so (zh-Hant), or names no
/// script and a region that writes it (Taiwan, Hong Kong, Macau);
/// otherwise simplified. A script counts only when the locale names it:
/// [Locale.scriptCode] is null otherwise, and the platforms pass only the
/// script a locale's tag names, as the KMP kit's `Locale.script` has it.
String labelForLocale(
  Locale locale,
  String english,
  String simplifiedChinese,
  String traditionalChinese,
) {
  if (locale.languageCode != 'zh') return english;
  final script = locale.scriptCode;
  if (script == 'Hant') return traditionalChinese;
  if (script == null &&
      _traditionalChineseRegions.contains(locale.countryCode)) {
    return traditionalChinese;
  }
  return simplifiedChinese;
}

/// The app's language, as Material's own labels take it: the locale
/// `Localizations` resolved, or the device's outside a `WidgetsApp`.
Locale appLocaleOf(BuildContext context) =>
    Localizations.maybeLocaleOf(context) ??
    WidgetsBinding.instance.platformDispatcher.locale;
