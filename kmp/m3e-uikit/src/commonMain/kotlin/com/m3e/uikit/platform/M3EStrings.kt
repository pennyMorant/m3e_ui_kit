package com.m3e.uikit.platform

import androidx.compose.runtime.Composable
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.ui.text.intl.Locale

/**
 * The few labels the kit supplies itself, as defaults its components'
 * callers can replace: in English, and in Chinese, simplified or
 * traditional. In any other language the English one is used; an app
 * translated further passes its own. The Flutter kit has the same table.
 */
internal enum class M3EString(
    private val english: String,
    private val simplifiedChinese: String,
    private val traditionalChinese: String,
) {
    Back("Back", "返回", "返回"),
    Clear("Clear", "清除", "清除"),
    QuickActions("Quick actions", "快捷操作", "快捷操作"),
    CloseActions("Close actions", "关闭操作", "關閉操作"),
    Search("Search...", "搜索", "搜尋"),
    Retry("Retry", "重试", "重試"),
    Cancel("Cancel", "取消", "取消"),

    // Compose's own words, which it says itself on Android (Compose UI's
    // default_error_message and in_progress): a field in error, and a wait.
    // The other kits say them where Compose would.
    InvalidInput("Invalid input", "输入无效", "輸入內容無效"),
    InProgress("In progress", "进行中", "處理中"),

    // Material's own snack bar pane title (m3c_snackbar_pane_title).
    SnackBarPaneTitle("Alert", "提醒", "快訊"),
    ;

    /**
     * The label in [locale]'s language. Chinese is traditional when the
     * locale says so (zh-Hant), or names no script and a region that writes
     * it (Taiwan, Hong Kong, Macau); otherwise simplified.
     *
     * A script counts only when the locale names it: Compose's
     * `Locale.script` is `java.util.Locale`'s on Android and `NSLocale`'s on
     * iOS, and neither infers one from the region (zh-TW has none). The
     * region is the platform's: on iOS `NSLocale`'s, which takes a region
     * override (`zh_US@rg=twzzzz` is in Taiwan); on Android
     * `java.util.Locale`'s, which keeps an override as an extension
     * (`-u-rg-twzzzz`) and the tag's own region, as Android's resources do.
     */
    fun forLocale(locale: Locale): String = when {
        locale.language != "zh" -> english
        locale.script == "Hant" -> traditionalChinese
        locale.script.isEmpty() && locale.region in TraditionalChineseRegions -> traditionalChinese
        else -> simplifiedChinese
    }
}

private val TraditionalChineseRegions = setOf("TW", "HK", "MO")

/** [string] in the current locale's language, as [M3EString.forLocale]. */
@Composable
@ReadOnlyComposable
internal fun m3eString(string: M3EString): String = string.forLocale(currentLocale())

/**
 * The composition's locale: on Android the first of `LocalConfiguration`'s,
 * which follows a per-app language and one the app provides itself, as the
 * kit's numbers and Compose's own words do; on iOS the app's language. A
 * change while the app runs recomposes the callers.
 */
@Composable
@ReadOnlyComposable
internal expect fun currentLocale(): Locale
