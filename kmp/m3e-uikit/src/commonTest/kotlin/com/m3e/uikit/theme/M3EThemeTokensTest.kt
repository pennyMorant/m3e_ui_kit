package com.m3e.uikit.theme

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class M3EThemeTokensTest {

    @Test
    fun lightExpressiveSurfaceLadderIsMonotonic() {
        val scheme = buildExpressiveFallbackColorScheme(M3EBrandPrimary, isDark = false)
        assertTrue(scheme.surface.luminance() > scheme.surfaceContainer.luminance())
        assertTrue(scheme.surfaceContainer.luminance() > scheme.surfaceContainerHigh.luminance())
        assertTrue(scheme.surfaceContainerHigh.luminance() > scheme.surfaceContainerHighest.luminance())
    }

    @Test
    fun darkExpressiveSurfaceLadderIsMonotonic() {
        val scheme = buildExpressiveFallbackColorScheme(M3EBrandPrimary, isDark = true)
        assertTrue(scheme.surface.luminance() < scheme.surfaceContainer.luminance())
        assertTrue(scheme.surfaceContainer.luminance() < scheme.surfaceContainerHigh.luminance())
        assertTrue(scheme.surfaceContainerHigh.luminance() < scheme.surfaceContainerHighest.luminance())
    }

    @Test
    fun negativeAccentMaintainsReadableContrastInLightAndDark() {
        val seeds = listOf(M3EBrandPrimary, Color(0xFF3F51B5), Color(0xFF777777))
        for (seed in seeds) {
            val light = M3EExtendedColors.from(
                scheme = buildExpressiveFallbackColorScheme(seed, isDark = false),
                isLight = true,
            )
            val dark = M3EExtendedColors.from(
                scheme = buildExpressiveFallbackColorScheme(seed, isDark = true),
                isLight = false,
            )
            assertTrue(light.negativeAccent.luminance() < 0.25f)
            assertTrue(dark.negativeAccent.luminance() > 0.45f)
        }
    }

    @Test
    fun financialTypographyRolesEnforceTabularFigures() {
        val typo = M3ETypography.from()
        assertEquals("tnum", typo.amountInput.fontFeatureSettings)
        assertEquals("tnum", typo.heroMetric.fontFeatureSettings)
        assertEquals("tnum", typo.featuredMetric.fontFeatureSettings)
        assertEquals("tnum", typo.supportingMetric.fontFeatureSettings)
        assertEquals("tnum", typo.compactMetric.fontFeatureSettings)
    }
}
