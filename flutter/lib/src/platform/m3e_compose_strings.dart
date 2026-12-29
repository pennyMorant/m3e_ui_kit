import 'package:flutter/widgets.dart';

import 'm3e_strings.dart';

/// The labels androidx.compose.material3 1.5.0 takes from its own resources
/// (its `Strings`) for the components this kit ports from it, in English
/// and in Chinese, simplified or traditional: Compose's translations.
///
/// In the KMP kit these components are Compose's own, which bring their
/// labels, so this table is the Flutter kit's alone; [M3EString] holds the
/// labels both kits supply themselves. The language is chosen as
/// [M3EString] chooses it ([labelForLocale]).
enum ComposeString {
  /// A button group's overflow button (m3c_button_group_more_options).
  buttonGroupMoreOptions('More options', '更多选项', '更多選項'),

  /// An app bar row's or column's overflow button
  /// (m3c_floating_toolbar_more_options).
  floatingToolbarMoreOptions('More options', '更多选项', '更多選項'),

  /// The action that expands a floating toolbar
  /// (m3c_floating_toolbar_expand).
  floatingToolbarExpand('Expand toolbar', '展开工具栏', '展開工具列'),

  /// The action that collapses a floating toolbar
  /// (m3c_floating_toolbar_collapse).
  floatingToolbarCollapse('Collapse toolbar', '收起工具栏', '收合工具列'),

  /// An expanded modal wide navigation rail's name
  /// (m3c_wide_navigation_rail_pane_title).
  wideNavigationRailPaneTitle('Navigation rail', '侧边导航栏', '導覽邊欄'),

  /// The action that closes a modal wide navigation rail
  /// (m3c_wide_navigation_rail_close_rail).
  wideNavigationRailCloseRail('Close rail', '关闭此栏', '關閉邊欄'),

  /// A bottom sheet's drag handle
  /// (m3c_bottom_sheet_drag_handle_description).
  bottomSheetDragHandle('Drag handle', '拖动手柄', '拖曳控點');

  const ComposeString(
    this._english,
    this._simplifiedChinese,
    this._traditionalChinese,
  );

  final String _english;
  final String _simplifiedChinese;
  final String _traditionalChinese;

  /// The label in [locale]'s language.
  String forLocale(Locale locale) =>
      labelForLocale(locale, _english, _simplifiedChinese, _traditionalChinese);

  /// The label in the app's language.
  String of(BuildContext context) => forLocale(appLocaleOf(context));
}
