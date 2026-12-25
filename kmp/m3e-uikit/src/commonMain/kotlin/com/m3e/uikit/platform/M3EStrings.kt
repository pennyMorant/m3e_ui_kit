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
    ;

    /**
     * The label in [locale]'s language. Chinese is traditional when the
     * locale says so (zh-Hant), or names no script and a region that writes
     * it (Taiwan, Hong Kong, Macau); otherwise simplified.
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
internal fun m3eString(string: M3EString): String = string.forLocale(Locale.current)
