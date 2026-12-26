package com.m3e.uikit.platform

import androidx.compose.ui.text.intl.Locale
import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The labels' Chinese on iOS, where Compose's `Locale` is an `NSLocale`
 * (Compose's current one is the first of `NSLocale.preferredLanguages`).
 */
class M3EStringsIosTest {
    @Test
    fun aRegionOverrideIsTheRegion() {
        // NSLocale's countryCode applies a region override, as Apple's
        // Locale.region does (the SwiftUI kit reads it the same way); the
        // script stays the one the identifier names, none.
        for (identifier in listOf("zh_US@rg=twzzzz", "zh-US-u-rg-twzzzz")) {
            val locale = Locale(identifier)
            assertEquals("TW", locale.region, identifier)
            assertEquals("", locale.script, identifier)
            assertEquals("關閉操作", M3EString.CloseActions.forLocale(locale), identifier)
        }
        assertEquals("关闭操作", M3EString.CloseActions.forLocale(Locale("zh-Hans-US-u-rg-twzzzz")))
    }
}
