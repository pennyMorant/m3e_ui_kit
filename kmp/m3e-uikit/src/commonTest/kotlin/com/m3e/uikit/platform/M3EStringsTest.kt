package com.m3e.uikit.platform

import androidx.compose.ui.text.intl.Locale
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

class M3EStringsTest {
    private fun closeActions(tag: String) = M3EString.CloseActions.forLocale(Locale(tag))

    @Test
    fun englishAndEveryOtherLanguageGetEnglish() {
        assertEquals("Close actions", closeActions("en-US"))
        assertEquals("Close actions", closeActions("fr-FR"))
        assertEquals("Close actions", closeActions("ja-JP"))
    }

    @Test
    fun chineseIsSimplifiedUnlessTheLocaleSaysTraditional() {
        assertEquals("关闭操作", closeActions("zh"))
        assertEquals("关闭操作", closeActions("zh-CN"))
        assertEquals("关闭操作", closeActions("zh-SG"))
        assertEquals("关闭操作", closeActions("zh-Hans"))
    }

    @Test
    fun theScriptDecidesBeforeTheRegion() {
        assertEquals("關閉操作", closeActions("zh-Hant"))
        assertEquals("關閉操作", closeActions("zh-Hant-CN"))
        assertEquals("关闭操作", closeActions("zh-Hans-HK"))
        assertEquals("关闭操作", closeActions("zh-Hans-TW"))
        assertEquals("关闭操作", closeActions("zh-Hans-MO"))
    }

    @Test
    fun aScriptCountsOnlyWhenTheLocaleNamesIt() {
        // Neither platform infers one from the region (zh-TW's likely script
        // is Hant, zh-CN's Hans): Compose's Locale.script is
        // java.util.Locale's on Android and NSLocale's scriptCode on iOS,
        // both empty unless the tag names a script. The region decides.
        for (tag in listOf("zh", "zh-CN", "zh-SG", "zh-TW", "zh-HK", "zh-MO")) {
            assertEquals("", Locale(tag).script, tag)
        }
        assertEquals("Hant", Locale("zh-Hant-TW").script)
        assertEquals("Hans", Locale("zh-Hans-TW").script)
    }

    @Test
    fun withoutAScriptTaiwanHongKongAndMacauGetTraditional() {
        assertEquals("關閉操作", closeActions("zh-TW"))
        assertEquals("關閉操作", closeActions("zh-HK"))
        assertEquals("關閉操作", closeActions("zh-MO"))
    }

    @Test
    fun everyLabelHasAllThree() {
        for (string in M3EString.entries) {
            val english = string.forLocale(Locale("en"))
            val simplified = string.forLocale(Locale("zh-CN"))
            val traditional = string.forLocale(Locale("zh-TW"))
            for (label in listOf(english, simplified, traditional)) {
                assertTrue(label.isNotBlank(), "$string has a blank label")
            }
            assertNotEquals(english, simplified, "$string is not translated")
        }
    }
}
