package com.m3e.uikit.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.sp
import kotlin.test.Test
import kotlin.test.assertEquals

class M3ETypographyTest {

    private fun Typography.slots(): List<Pair<String, TextStyle>> = listOf(
        "displayLarge" to displayLarge,
        "displayMedium" to displayMedium,
        "displaySmall" to displaySmall,
        "headlineLarge" to headlineLarge,
        "headlineMedium" to headlineMedium,
        "headlineSmall" to headlineSmall,
        "titleLarge" to titleLarge,
        "titleMedium" to titleMedium,
        "titleSmall" to titleSmall,
        "bodyLarge" to bodyLarge,
        "bodyMedium" to bodyMedium,
        "bodySmall" to bodySmall,
        "labelLarge" to labelLarge,
        "labelMedium" to labelMedium,
        "labelSmall" to labelSmall,
    )

    @Test
    fun keepsMaterialsLineHeightStyleAndPlatformStyle() {
        // Without them a one-line body is trimmed to about its font size
        // instead of its line height, unlike Material's text and Flutter's.
        val material = Typography().slots().toMap()
        for ((name, style) in M3EBaseTypography.slots()) {
            val expected = material.getValue(name)
            assertEquals(expected.lineHeightStyle, style.lineHeightStyle, name)
            assertEquals(expected.platformStyle, style.platformStyle, name)
        }
    }

    @Test
    fun setsTheKitsMetricsWithoutLetterSpacing() {
        for ((name, style) in M3EBaseTypography.slots()) {
            assertEquals(0.sp, style.letterSpacing, name)
        }
        assertEquals(14.sp, M3EBaseTypography.bodyMedium.fontSize)
        assertEquals(20.sp, M3EBaseTypography.bodyMedium.lineHeight)
    }
}
