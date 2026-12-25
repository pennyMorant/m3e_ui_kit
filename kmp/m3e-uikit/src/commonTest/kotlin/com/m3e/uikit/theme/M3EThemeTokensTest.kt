package com.m3e.uikit.theme

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import com.m3e.uikit.color.GOLDEN_SEEDS
import com.m3e.uikit.primitives.trendChipContainer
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
    fun trendChipLabelsKeepAaContrast() {
        // The metric tile's trend chip draws its label in the trend colour
        // (negativeAccent, or tertiary) on a wash of it over the tile's card.
        // WCAG AA for small text: 4.5:1.
        for (seed in GOLDEN_SEEDS) {
            for (isDark in listOf(false, true)) {
                val scheme = buildExpressiveFallbackColorScheme(Color(seed), isDark)
                val extended = M3EExtendedColors.from(scheme, isLight = !isDark)
                for (trend in listOf(extended.negativeAccent, scheme.tertiary)) {
                    val ratio = contrastRatio(trend, trendChipContainer(trend, extended))
                    assertTrue(ratio >= 4.5f, "seed ${seed.toString(16)} dark=$isDark: contrast $ratio")
                }
            }
        }
    }

    @Test
    fun negativeAccentReadsOnTheSurfaces() {
        // Amounts an app shows in negativeAccent sit on the page or a card.
        for (seed in GOLDEN_SEEDS) {
            for (isDark in listOf(false, true)) {
                val scheme = buildExpressiveFallbackColorScheme(Color(seed), isDark)
                val extended = M3EExtendedColors.from(scheme, isLight = !isDark)
                for (background in listOf(scheme.surface, extended.tintedCardColor, scheme.surfaceContainerHigh)) {
                    val ratio = contrastRatio(extended.negativeAccent, background)
                    assertTrue(ratio >= 4.5f, "seed ${seed.toString(16)} dark=$isDark: contrast $ratio")
                }
            }
        }
    }

    private fun contrastRatio(a: Color, b: Color): Float {
        val la = a.luminance()
        val lb = b.luminance()
        return (maxOf(la, lb) + 0.05f) / (minOf(la, lb) + 0.05f)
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
