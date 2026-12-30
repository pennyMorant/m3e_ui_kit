import Foundation

/// The few labels the kit supplies itself, as defaults its components'
/// callers can replace: in English, and in Chinese, simplified or
/// traditional. In any other language the English one is used; an app
/// translated further passes its own. The Flutter and KMP kits have the
/// same table, and `tools/check_kits.py` keeps the three alike.
enum M3EString: CaseIterable, Sendable {
    case back
    case clear
    case quickActions
    case closeActions
    case search
    case retry
    case cancel
    case invalidInput
    case inProgress
    case snackBarPaneTitle

    private var labels: (english: String, simplifiedChinese: String, traditionalChinese: String) {
        switch self {
        case .back: ("Back", "返回", "返回")
        case .clear: ("Clear", "清除", "清除")
        case .quickActions: ("Quick actions", "快捷操作", "快捷操作")
        case .closeActions: ("Close actions", "关闭操作", "關閉操作")
        case .search: ("Search...", "搜索", "搜尋")
        case .retry: ("Retry", "重试", "重試")
        case .cancel: ("Cancel", "取消", "取消")
        // Compose's own words (Compose UI's default_error_message and
        // in_progress), which TalkBack says on Android: a field in error,
        // and a wait.
        case .invalidInput: ("Invalid input", "输入无效", "輸入內容無效")
        case .inProgress: ("In progress", "进行中", "處理中")
        // Material's snack bar pane title (m3c_snackbar_pane_title), which
        // the KMP kit's snack bar takes; iOS announces the message itself.
        case .snackBarPaneTitle: ("Alert", "提醒", "快訊")
        }
    }

    /// The label in `locale`'s language. Chinese is traditional when the
    /// locale says so (zh-Hant), or names no script and a region that
    /// writes it (Taiwan, Hong Kong, Macau); otherwise simplified. A script
    /// counts only when the locale's identifier names it, and the region is
    /// the locale's region override when it has one (`zh_US@rg=twzzzz` is
    /// traditional).
    func forLocale(_ locale: Locale) -> String {
        Self.label(labels.english, labels.simplifiedChinese, labels.traditionalChinese, in: locale)
    }

    /// The one of three labels that is in `locale`'s language, as
    /// ``forLocale(_:)`` has it: for a label this kit alone needs.
    static func label(
        _ english: String, _ simplifiedChinese: String, _ traditionalChinese: String, in locale: Locale
    ) -> String {
        guard locale.language.languageCode?.identifier == "zh" else { return english }
        // Only a script the identifier names: `Locale.Language.script`
        // infers the likely one (zh_TW is Hant, zh is Hans), which would
        // leave the region nothing to decide.
        if let script = Locale.Components(locale: locale).languageComponents.script?.identifier {
            return script == "Hant" ? traditionalChinese : simplifiedChinese
        }
        if let region = locale.region?.identifier, Self.traditionalChineseRegions.contains(region) {
            return traditionalChinese
        }
        return simplifiedChinese
    }

    private static let traditionalChineseRegions: Set<String> = ["TW", "HK", "MO"]
}
