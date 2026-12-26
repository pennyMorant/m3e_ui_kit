package com.m3e.uikit.platform

import kotlin.test.Test
import kotlin.test.assertEquals

/**
 * The amount field's default placeholder: a zero with two decimals, as the
 * locale writes numbers (java.text.NumberFormat on Android,
 * NSNumberFormatter on iOS).
 */
class M3ENumberFormatTest {
    @Test
    fun englishAndJapaneseWriteAPoint() {
        assertEquals("0.00", zeroAmountText("en-US"))
        assertEquals("0.00", zeroAmountText("ja-JP"))
    }

    @Test
    fun germanAndFrenchWriteAComma() {
        assertEquals("0,00", zeroAmountText("de-DE"))
        assertEquals("0,00", zeroAmountText("fr-FR"))
    }

    @Test
    fun theRegionDecides() {
        // Swiss German writes a point.
        assertEquals("0.00", zeroAmountText("de-CH"))
    }

    @Test
    fun aLocaleWithItsOwnDigitsWritesThem() {
        // Egyptian Arabic: Arabic-Indic digits and the Arabic decimal separator.
        assertEquals("\u0660\u066B\u0660\u0660", zeroAmountText("ar-EG"))
    }

    @Test
    fun aLocaleThePlatformDoesNotKnowWritesAPoint() {
        assertEquals("0.00", zeroAmountText("xx-YY"))
        assertEquals("0.00", zeroAmountText("und"))
    }
}
