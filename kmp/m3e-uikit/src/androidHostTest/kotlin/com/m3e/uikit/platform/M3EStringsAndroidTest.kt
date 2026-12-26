package com.m3e.uikit.platform

import androidx.compose.ui.text.intl.Locale
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The labels' Chinese on Android, where Compose's `Locale` is a
 * `java.util.Locale`.
 */
class M3EStringsAndroidTest {
    @Test
    fun aRegionOverrideLeavesTheRegionAsTheTagHasIt() {
        // java.util.Locale keeps `-u-rg-twzzzz` as an extension: its region
        // is still the United States, and Android's own resources, which
        // ignore the extension too, would be simplified Chinese (zh-US's
        // likely script, Hans).
        val locale = Locale("zh-US-u-rg-twzzzz")
        assertEquals("US", locale.region)
        assertEquals("", locale.script)
        assertEquals("关闭操作", M3EString.CloseActions.forLocale(locale))
    }
}
