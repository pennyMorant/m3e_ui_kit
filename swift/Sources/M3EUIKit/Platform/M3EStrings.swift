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

    private var labels: (english: String, simplifiedChinese: String, traditionalChinese: String) {
        switch self {
        case .back: ("Back", "返回", "返回")
        case .clear: ("Clear", "清除", "清除")
        case .quickActions: ("Quick actions", "快捷操作", "快捷操作")
        case .closeActions: ("Close actions", "关闭操作", "關閉操作")
        case .search: ("Search...", "搜索", "搜尋")
        case .retry: ("Retry", "重试", "重試")
        case .cancel: ("Cancel", "取消", "取消")
        }
    }

    /// The label in `locale`'s language. Chinese is traditional when the
    /// locale says so (zh-Hant), or names no script and a region that
    /// writes it (Taiwan, Hong Kong, Macau); otherwise simplified.
    func forLocale(_ locale: Locale) -> String {
        let language = locale.language
        guard language.languageCode?.identifier == "zh" else { return labels.english }
        if let script = language.script?.identifier {
            return script == "Hant" ? labels.traditionalChinese : labels.simplifiedChinese
        }
        if let region = locale.region?.identifier, Self.traditionalChineseRegions.contains(region) {
            return labels.traditionalChinese
        }
        return labels.simplifiedChinese
    }

    private static let traditionalChineseRegions: Set<String> = ["TW", "HK", "MO"]
}
